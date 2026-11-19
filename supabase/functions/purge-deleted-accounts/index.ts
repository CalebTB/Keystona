// purge-deleted-accounts: permanently deletes accounts whose 30-day window ended.
//
// verify_jwt = false; authenticated by header x-cron-secret (Vault secret, daily
// pg_cron job). For each profile with account_status = 'pending_deletion' and
// deletion_scheduled_at <= now():
//   1. delete every storage object under "{uid}/" in ALL buckets (all current
//      buckets use a {uid}/... root; the exports bucket does too),
//   2. RevenueCat DELETE subscriber (only if REVENUECAT_SECRET_KEY is set),
//   3. Apple token revoke: skipped (no Apple refresh token is stored; see report),
//   4. delete properties (cascades to feature tables), then the project child
//      tables that reference auth.users with NO ACTION,
//   5. auth.admin.deleteUser (cascades profile, export requests).
// If steps 1 or 4 fail the user is left pending and retried next run. Idempotent.
// Logs counts only, never ids, emails or paths.

import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";
import { cronAuthorized } from "../_shared/cron_auth.ts";

const BATCH = 20;
const NO_ACTION_CHILDREN = [
  "project_photos", "project_journal_notes", "project_budget_items",
  "project_budget_categories", "project_trips", "project_contractor_payments",
  "project_contractors", "project_photo_pairs", "project_steps",
];

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

async function listFiles(admin: SupabaseClient, bucket: string, prefix: string, out: string[]) {
  for (let offset = 0; ; offset += 100) {
    const { data, error } = await admin.storage.from(bucket).list(prefix, { limit: 100, offset });
    if (error) throw new Error("storage_list_failed");
    if (!data || data.length === 0) break;
    for (const item of data) {
      const path = `${prefix}/${item.name}`;
      if (item.id === null) await listFiles(admin, bucket, path, out); // folder
      else out.push(path);
    }
    if (data.length < 100) break;
  }
}

async function purgeStorage(admin: SupabaseClient, uid: string, buckets: string[]): Promise<number> {
  let removed = 0;
  for (const bucket of buckets) {
    const files: string[] = [];
    await listFiles(admin, bucket, uid, files);
    for (let i = 0; i < files.length; i += 100) {
      const { error } = await admin.storage.from(bucket).remove(files.slice(i, i + 100));
      if (error) throw new Error("storage_remove_failed");
      removed += Math.min(100, files.length - i);
    }
  }
  return removed;
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return reply({ error: "method_not_allowed" }, 405);
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
  if (!(await cronAuthorized(req, admin))) return reply({ error: "unauthorized" }, 401);

  const stats = { due: 0, purged: 0, failed: 0, files: 0, rc_deleted: 0 };
  try {
    const { data: due, error } = await admin.from("profiles").select("id")
      .eq("account_status", "pending_deletion")
      .lte("deletion_scheduled_at", new Date().toISOString())
      .order("deletion_scheduled_at").limit(BATCH);
    if (error) throw new Error("due_query_failed");
    stats.due = due?.length ?? 0;
    if (stats.due === 0) return reply({ ok: true, ...stats });

    const { data: bucketRows } = await admin.storage.listBuckets();
    const buckets = (bucketRows ?? []).map((b) => b.id);
    const rcKey = Deno.env.get("REVENUECAT_SECRET_KEY");

    for (const { id: uid } of due!) {
      try {
        stats.files += await purgeStorage(admin, uid, buckets);

        if (rcKey) {
          const res = await fetch(`https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(uid)}`, {
            method: "DELETE",
            headers: { Authorization: `Bearer ${rcKey}` },
          });
          if (res.ok) stats.rc_deleted++;
        }

        const { error: pErr } = await admin.from("properties").delete().eq("user_id", uid);
        if (pErr) throw new Error("properties_delete_failed");
        // NO ACTION FKs to auth.users: clear them or deleteUser would fail.
        for (const t of NO_ACTION_CHILDREN) {
          const { error: cErr } = await admin.from(t).delete().eq("user_id", uid);
          if (cErr) throw new Error(`child_delete_failed`);
        }
        await admin.from("project_documents").delete().eq("linked_by", uid);
        await admin.from("projects").delete().eq("user_id", uid);

        const { error: dErr } = await admin.auth.admin.deleteUser(uid);
        if (dErr && !/not.?found/i.test(dErr.message)) throw new Error("auth_delete_failed");
        stats.purged++;
      } catch (e) {
        stats.failed++;
        await captureError(e, { fn: "purge-deleted-accounts" });
      }
    }
    console.log(`purge-deleted-accounts: due=${stats.due} purged=${stats.purged} failed=${stats.failed} files=${stats.files} rc_deleted=${stats.rc_deleted}`);
    return reply({ ok: true, ...stats });
  } catch (e) {
    await captureError(e, { fn: "purge-deleted-accounts" });
    console.error("purge-deleted-accounts: run failed");
    return reply({ ok: false, ...stats }, 500);
  }
});
