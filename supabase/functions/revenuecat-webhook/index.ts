// RevenueCat webhook (verify_jwt = false; authenticated by a shared header).
//
// Auth: constant-time compare of the Authorization header with env
// REVENUECAT_WEBHOOK_AUTH. If the env is unset every call is rejected (401) and
// the misconfiguration is logged once per isolate.
// Flow: dedupe event.id in subscription_events -> re-fetch subscriber -> write
// profile. After auth it always answers 200 so RevenueCat does not retry forever;
// a failed sync removes the event row so a manual redelivery can run again.
// No emails or subscriber attributes are logged or stored.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";
import { isUuid, syncSubscriberToProfile } from "../_shared/revenuecat.ts";

let warnedUnset = false;

async function safeEqual(a: string, b: string): Promise<boolean> {
  const enc = new TextEncoder();
  const [da, db] = await Promise.all([
    crypto.subtle.digest("SHA-256", enc.encode(a)),
    crypto.subtle.digest("SHA-256", enc.encode(b)),
  ]);
  const x = new Uint8Array(da);
  const y = new Uint8Array(db);
  let diff = 0;
  for (let i = 0; i < x.length; i++) diff |= x[i] ^ y[i];
  return diff === 0;
}

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return reply({ error: "method_not_allowed" }, 405);

  const expected = Deno.env.get("REVENUECAT_WEBHOOK_AUTH");
  if (!expected) {
    if (!warnedUnset) {
      warnedUnset = true;
      console.error("revenuecat-webhook: REVENUECAT_WEBHOOK_AUTH is not set; rejecting all calls");
    }
    return reply({ error: "unauthorized" }, 401);
  }
  const provided = req.headers.get("Authorization") ?? "";
  if (!(await safeEqual(provided, expected))) return reply({ error: "unauthorized" }, 401);

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  let eventId = "";
  try {
    const body = await req.json();
    const ev = body?.event ?? {};
    eventId = String(ev.id ?? "");
    if (!eventId) return reply({ ok: true, ignored: "no_event_id" });

    // Candidate uids: app_user_id, transfer participants, then uuid aliases.
    const candidates = new Set<string>();
    const add = (v: unknown) => { if (isUuid(v)) candidates.add(v.toLowerCase()); };
    add(ev.app_user_id);
    for (const v of ev.transferred_from ?? []) add(v);
    for (const v of ev.transferred_to ?? []) add(v);
    if (candidates.size === 0) {
      add(ev.original_app_user_id);
      for (const v of ev.aliases ?? []) add(v);
    }
    // `$RCAnonymousID:` ids never match isUuid, so anonymous events end here.
    if (candidates.size === 0) return reply({ ok: true, ignored: "anonymous" });

    const { error: dupErr } = await admin.from("subscription_events").insert({
      event_id: eventId,
      user_id: [...candidates][0],
      type: String(ev.type ?? ""),
      payload: {
        type: ev.type ?? null,
        product_id: ev.product_id ?? null,
        store: ev.store ?? null,
        environment: ev.environment ?? null,
        event_timestamp_ms: ev.event_timestamp_ms ?? null,
      },
    });
    if (dupErr) {
      if (dupErr.code === "23505") return reply({ ok: true, duplicate: true });
      throw new Error("event_insert_failed");
    }

    let failed = 0;
    for (const uid of candidates) {
      const r = await syncSubscriberToProfile(admin, uid);
      if (!r.ok) {
        failed++;
        if (r.code === "no_secret_key") console.error("revenuecat-webhook: REVENUECAT_SECRET_KEY is not set");
        else await captureError(new Error(`sync_${r.code}`), { fn: "revenuecat-webhook" });
      }
    }
    if (failed > 0) {
      await admin.from("subscription_events").delete().eq("event_id", eventId);
    }
    console.log(`revenuecat-webhook: type=${ev.type ?? "?"} synced=${candidates.size - failed} failed=${failed}`);
    return reply({ ok: true, synced: candidates.size - failed, failed });
  } catch (e) {
    await captureError(e, { fn: "revenuecat-webhook" });
    console.error("revenuecat-webhook: unexpected error");
    if (eventId) {
      try { await admin.from("subscription_events").delete().eq("event_id", eventId); } catch { /* ignore */ }
    }
    return reply({ ok: false });
  }
});
