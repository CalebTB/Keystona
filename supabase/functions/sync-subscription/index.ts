// sync-subscription (verify_jwt = true): re-fetches RevenueCat for the CALLER and
// writes tier/period/expiry. The uid comes from the verified token, never the body.
//   200 {tier, active}            synced
//   401 unauthorized
//   503 {code: "revenuecat_not_configured"}   REVENUECAT_SECRET_KEY missing: client skips
//   502 {code: "sync_failed"}

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";
import { syncSubscriberToProfile } from "../_shared/revenuecat.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
  const { data, error } = await admin.auth.getUser(token);
  if (error || !data?.user) return reply({ error: "unauthorized" }, 401);

  try {
    const r = await syncSubscriberToProfile(admin, data.user.id);
    if (r.ok) return reply({ tier: r.tier, active: r.active });
    if (r.code === "no_secret_key") return reply({ code: "revenuecat_not_configured" }, 503);
    await captureError(new Error(`sync_${r.code}`), { fn: "sync-subscription" });
    return reply({ code: "sync_failed" }, 502);
  } catch (e) {
    await captureError(e, { fn: "sync-subscription" });
    return reply({ code: "sync_failed" }, 502);
  }
});
