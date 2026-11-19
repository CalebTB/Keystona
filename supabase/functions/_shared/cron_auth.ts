// Authenticates internal callers (pg_cron / pg_net) by the x-cron-secret header.
// The secret lives in Vault ('internal_cron_secret'); internal_cron_secret_ok()
// (service_role only) compares it. An optional env PURGE_CRON_SECRET is also
// accepted, compared in constant time.

import type { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

async function digest(s: string): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)));
}

export async function cronAuthorized(req: Request, admin: SupabaseClient): Promise<boolean> {
  const provided = req.headers.get("x-cron-secret") ?? "";
  if (!provided) return false;

  const envSecret = Deno.env.get("PURGE_CRON_SECRET");
  if (envSecret) {
    const [a, b] = await Promise.all([digest(provided), digest(envSecret)]);
    let diff = 0;
    for (let i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
    if (diff === 0) return true;
  }
  const { data, error } = await admin.rpc("internal_cron_secret_ok", { p_secret: provided });
  return !error && data === true;
}
