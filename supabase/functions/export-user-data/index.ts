// export-user-data: builds a user's data export for one data_export_requests row.
//
// Trigger: request_data_export() POSTs {request_id} through pg_net right after the
// insert; a pg_cron job every 10 min re-posts requests stuck in requested/processing.
// Auth: header x-cron-secret (internal only, verify_jwt = false).
//
// Output (private `exports` bucket, folder {uid}/{request_id}/):
//   export.json, tables/<name>.csv, index.html (link page with 7-day signed links
//   to every original document file). Supabase serves HTML from Storage as
//   text/plain, so the email carries the links; the app can also list the folder.
// Email: only when RESEND_API_KEY is set; otherwise the request is marked `ready`
// and "email not configured" is logged. No PII is ever logged.
// Files are linked, not zipped (Edge Function memory / wall-clock limits).

import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";
import { cronAuthorized } from "../_shared/cron_auth.ts";

const SEVEN_DAYS = 7 * 24 * 60 * 60;
const MAX_DOC_LINKS = 1000;
const MAX_ATTEMPTS = 3;

// [table, filter column]; project children are filtered by project ids.
const USER_TABLES = [
  "properties", "systems", "appliances", "maintenance_tasks", "task_completions",
  "task_skips", "emergency_contacts", "utility_shutoffs", "insurance_info",
  "item_service_log", "documents", "projects", "item_photos", "shutoff_photos",
  "completion_photos", "home_reports",
];
const PROJECT_CHILDREN = [
  "project_budget_categories", "project_budget_items", "project_contractor_payments",
  "project_contractors", "project_journal_notes", "project_phases", "project_photos",
  "project_photo_pairs", "project_steps", "project_trips", "project_documents",
];

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

async function fetchAll(
  admin: SupabaseClient,
  table: string,
  col: string,
  values: string[],
): Promise<Record<string, unknown>[]> {
  const out: Record<string, unknown>[] = [];
  if (values.length === 0) return out;
  for (let from = 0; ; from += 1000) {
    const q = admin.from(table).select("*").range(from, from + 999);
    const { data, error } = await (values.length === 1 ? q.eq(col, values[0]) : q.in(col, values));
    if (error) throw new Error(`fetch_${table}_failed`);
    out.push(...(data ?? []));
    if (!data || data.length < 1000) break;
  }
  return out;
}

function csvCell(v: unknown): string {
  if (v === null || v === undefined) return "";
  const s = typeof v === "object" ? JSON.stringify(v) : String(v);
  return /[",\n\r]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
}
function toCsv(rows: Record<string, unknown>[]): string {
  if (rows.length === 0) return "";
  const cols = [...new Set(rows.flatMap((r) => Object.keys(r)))];
  return [cols.join(","), ...rows.map((r) => cols.map((c) => csvCell(r[c])).join(","))].join("\n");
}
function esc(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]!));
}

async function put(admin: SupabaseClient, path: string, body: string, type: string) {
  const { error } = await admin.storage.from("exports").upload(path, new Blob([body], { type }), {
    upsert: true,
    contentType: type,
  });
  if (error) throw new Error("upload_failed");
}

async function signed(admin: SupabaseClient, bucket: string, paths: string[]) {
  const { data, error } = await admin.storage.from(bucket).createSignedUrls(paths, SEVEN_DAYS);
  if (error) throw new Error("sign_failed");
  return data ?? [];
}

/** Optional email via Resend. Returns true only when an email was accepted. */
async function sendEmail(to: string | null, link: string): Promise<boolean | "unconfigured"> {
  const key = Deno.env.get("RESEND_API_KEY");
  if (!key) return "unconfigured";
  if (!to) return false;
  const from = Deno.env.get("EXPORT_FROM_EMAIL") ?? "Keystona <onboarding@resend.dev>";
  const res = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      from,
      to: [to],
      subject: "Your Keystona data export is ready",
      text: `Your export is ready. The link works for 7 days:\n\n${link}\n`,
    }),
  });
  return res.ok;
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return reply({ error: "method_not_allowed" }, 405);
  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );
  if (!(await cronAuthorized(req, admin))) return reply({ error: "unauthorized" }, 401);

  let requestId = "";
  try {
    const body = await req.json().catch(() => ({}));
    requestId = String(body?.request_id ?? "");
    if (!/^[0-9a-f-]{36}$/i.test(requestId)) return reply({ error: "bad_request" }, 400);

    const { data: reqRow } = await admin.from("data_export_requests")
      .select("id, user_id, kind, status, attempts").eq("id", requestId).maybeSingle();
    if (!reqRow) return reply({ ok: true, skipped: "not_found" });
    if (reqRow.status !== "requested" && reqRow.status !== "processing") {
      return reply({ ok: true, skipped: reqRow.status });
    }
    if (reqRow.attempts >= MAX_ATTEMPTS) {
      await admin.from("data_export_requests").update({ status: "failed", error_code: "max_attempts" })
        .eq("id", requestId);
      return reply({ ok: false, error: "max_attempts" });
    }
    await admin.from("data_export_requests").update({
      status: "processing",
      started_at: new Date().toISOString(),
      attempts: reqRow.attempts + 1,
    }).eq("id", requestId);

    const uid: string = reqRow.user_id;
    const folder = `${uid}/${requestId}`;
    const counts: Record<string, number> = {};
    const exportJson: Record<string, unknown> = {
      generated_at: new Date().toISOString(),
      kind: reqRow.kind,
    };

    const { data: profile } = await admin.from("profiles")
      .select("id, display_name, email, timezone, climate_zone, created_at").eq("id", uid).maybeSingle();

    let docRows: Record<string, unknown>[] = [];
    if (reqRow.kind === "full") {
      exportJson.profile = profile;
      const projectIds: string[] = [];
      for (const t of USER_TABLES) {
        const rows = await fetchAll(admin, t, "user_id", [uid]);
        if (t === "documents") {
          docRows = rows;
          for (const r of rows) delete r.search_vector;
        }
        if (t === "projects") projectIds.push(...rows.map((r) => String(r.id)));
        exportJson[t] = rows;
        counts[t] = rows.length;
        if (rows.length) await put(admin, `${folder}/tables/${t}.csv`, toCsv(rows), "text/csv");
      }
      for (const t of PROJECT_CHILDREN) {
        const rows = await fetchAll(admin, t, "project_id", projectIds);
        exportJson[t] = rows;
        counts[t] = rows.length;
        if (rows.length) await put(admin, `${folder}/tables/${t}.csv`, toCsv(rows), "text/csv");
      }
      await put(admin, `${folder}/export.json`, JSON.stringify(exportJson, null, 2), "application/json");
    } else {
      docRows = await fetchAll(admin, "documents", "user_id", [uid]);
      counts.documents = docRows.length;
    }

    // Links to the original files (documents bucket), newest first, capped.
    // Only sign files under the requester's own folder: file_path is
    // client-written, and the service role would sign any path it is given.
    const live = docRows.filter((d) =>
      !d.deleted_at && typeof d.file_path === "string" &&
      String(d.file_path).startsWith(`${uid}/`) && !String(d.file_path).includes("..")
    )
      .sort((a, b) => String(b.created_at).localeCompare(String(a.created_at)))
      .slice(0, MAX_DOC_LINKS);
    const urls = live.length ? await signed(admin, "documents", live.map((d) => String(d.file_path))) : [];
    const docLinks = live.map((d, i) => ({ name: String(d.name ?? "Document"), url: urls[i]?.signedUrl ?? "" }))
      .filter((l) => l.url);

    const dataLinks: { name: string; url: string }[] = [];
    if (reqRow.kind === "full") {
      const paths = [`${folder}/export.json`, ...Object.entries(counts)
        .filter(([, n]) => n > 0).map(([t]) => `${folder}/tables/${t}.csv`)];
      const s = await signed(admin, "exports", paths);
      for (const [i, p] of paths.entries()) {
        if (s[i]?.signedUrl) dataLinks.push({ name: p.slice(folder.length + 1), url: s[i].signedUrl });
      }
    }
    const li = (l: { name: string; url: string }) => `<li><a href="${esc(l.url)}">${esc(l.name)}</a></li>`;
    const html = `<!doctype html><html><head><meta charset="utf-8"><title>Keystona export</title></head><body>` +
      `<h1>Your Keystona export</h1><p>Links work for 7 days.</p>` +
      (dataLinks.length ? `<h2>Data</h2><ul>${dataLinks.map(li).join("")}</ul>` : "") +
      (docLinks.length ? `<h2>Documents</h2><ul>${docLinks.map(li).join("")}</ul>` : "") +
      `</body></html>`;
    await put(admin, `${folder}/index.html`, html, "text/html");
    const [page] = await signed(admin, "exports", [`${folder}/index.html`]);

    const mail = await sendEmail((profile?.email as string | null) ?? null, page?.signedUrl ?? "");
    if (mail === "unconfigured") console.log("export-user-data: email not configured; request marked ready");

    await admin.from("data_export_requests").update({
      status: mail === true ? "sent" : "ready",
      email_sent: mail === true,
      completed_at: new Date().toISOString(),
      expires_at: new Date(Date.now() + SEVEN_DAYS * 1000).toISOString(),
      file_path: `${folder}/index.html`,
      error_code: null,
    }).eq("id", requestId);

    console.log(`export-user-data: done kind=${reqRow.kind} tables=${Object.keys(counts).length} docs=${docLinks.length}`);
    return reply({ ok: true, status: mail === true ? "sent" : "ready" });
  } catch (e) {
    await captureError(e, { fn: "export-user-data" });
    console.error("export-user-data: failed");
    if (requestId) {
      // Leave `processing` so the cron retries until MAX_ATTEMPTS; record the code only.
      try {
        await admin.from("data_export_requests")
          .update({ error_code: (e as Error)?.message?.slice(0, 40) ?? "error" }).eq("id", requestId);
      } catch { /* ignore */ }
    }
    return reply({ ok: false }, 500);
  }
});
