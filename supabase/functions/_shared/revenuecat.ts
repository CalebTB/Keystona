// Shared RevenueCat helpers for revenuecat-webhook and sync-subscription.
//
// Source of truth is a re-fetch of the subscriber (GET /v1/subscribers/{id}),
// never the webhook body, so event order and duplicates do not matter.
// Never log emails or subscriber attributes; ids are uuids and safe to omit anyway.

import type { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

/** Entitlement id in the RevenueCat dashboard and in the Flutter code
 * (subscription_provider.dart: `entitlements.active.containsKey('Keystona Pro')`). */
export const ENTITLEMENT_ID = "Keystona Pro";

const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function isUuid(v: unknown): v is string {
  return typeof v === "string" && UUID_RE.test(v);
}

export type SyncResult =
  | { ok: true; tier: "free" | "premium"; active: boolean }
  | { ok: false; code: "no_secret_key" | "revenuecat_error" | "db_error" };

/** Re-fetches the subscriber and writes the derived state with the service role. */
export async function syncSubscriberToProfile(
  admin: SupabaseClient,
  uid: string,
): Promise<SyncResult> {
  const key = Deno.env.get("REVENUECAT_SECRET_KEY");
  if (!key) return { ok: false, code: "no_secret_key" };

  let sub: Record<string, any>;
  try {
    const res = await fetch(
      `https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(uid)}`,
      { headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" } },
    );
    if (!res.ok) return { ok: false, code: "revenuecat_error" };
    sub = (await res.json())?.subscriber ?? {};
  } catch {
    return { ok: false, code: "revenuecat_error" };
  }

  const now = Date.now();
  const ent = sub.entitlements?.[ENTITLEMENT_ID];
  const expiresMs: number | null = ent?.expires_date ? Date.parse(ent.expires_date) : null;
  const active = !!ent && (expiresMs === null || expiresMs > now);

  const productId: string | null = ent?.product_identifier ?? null;
  const subscription = productId ? sub.subscriptions?.[productId] : null;
  const periodType: string | null = subscription?.period_type ?? null; // trial | normal | intro
  const period = periodType === "trial" || periodType === "intro" || periodType === "normal"
    ? periodType
    : null;

  const update: Record<string, unknown> = {
    subscription_tier: active ? "premium" : "free",
    subscription_period: ent ? period : null,
    subscription_expires_at: ent?.expires_date ?? null,
    subscription_product_id: productId,
    subscription_store: (subscription?.store as string | undefined) ?? null,
    subscription_id: (subscription?.store_transaction_id as string | undefined) ?? null,
  };
  if (active && period === "trial") {
    update.trial_started_at = ent?.purchase_date ?? subscription?.purchase_date ?? null;
    update.trial_ends_at = ent?.expires_date ?? null;
  }

  const { error } = await admin.from("profiles").update(update).eq("id", uid);
  if (error) return { ok: false, code: "db_error" };

  if (!active) {
    // A refunded/cancelled trial must not keep is_premium() true.
    await admin.from("profiles").update({ trial_ends_at: new Date().toISOString() })
      .eq("id", uid).gt("trial_ends_at", new Date().toISOString());
  }
  return { ok: true, tier: active ? "premium" : "free", active };
}
