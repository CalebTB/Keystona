// r: public report endpoint (verify_jwt = false; there is no user, the link IS the credential).
//
//   GET|HEAD /r/<22-char token>      serves the published PDF (streamed, never a storage URL)
//   GET|HEAD /r/verify/<KS-XXXXX>    minimal JSON: code, status, issue date, pages, city/state
//
// Status codes: 200 ok | 404 unknown token/code or PDF not ready | 405 other methods
//               410 turned off, expired, or owner unavailable | 429 rate limited | 500 error
//
// All lookups go through service-role RPCs (report_for_link / report_for_code), which hide
// revoked, expired and pending-deletion links. Views are counted for GET only and never for
// link-preview bots. The IP is only ever used as a salted hash for rate limiting (daily salt
// from Vault via report_ip_salt()). Logs carry no token, IP, address or file name.

import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";

const TOKEN_RE = /^[A-Za-z0-9_-]{22}$/;
const RATE_LIMIT_PER_MIN = 60;
const BOT_UA = /bot|crawl|spider|slurp|preview|facebookexternalhit|facebot|twitterbot|slackbot|slack-imgproxy|whatsapp|discord|linkedin|telegram|skype|embedly|iframely|applebot|imessage|google-?(read-?aloud|favicon)|curl|wget|python-requests|go-http-client|headlesschrome/i;

const BASE_HEADERS: Record<string, string> = {
  "Cache-Control": "private, no-store",
  "X-Robots-Tag": "noindex, nofollow",
  "Referrer-Policy": "no-referrer",
  "X-Content-Type-Options": "nosniff",
};

function text(body: string, status: number, extra: Record<string, string> = {}): Response {
  return new Response(body, {
    status,
    headers: { ...BASE_HEADERS, "Content-Type": "text/plain; charset=utf-8", ...extra },
  });
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...BASE_HEADERS, "Content-Type": "application/json" },
  });
}

async function sha256Hex(s: string): Promise<string> {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s));
  return Array.from(new Uint8Array(d)).map((b) => b.toString(16).padStart(2, "0")).join("");
}

let cachedSalt: { value: string; at: number } | null = null;

async function ipHash(admin: SupabaseClient, req: Request): Promise<string | null> {
  const raw = (req.headers.get("cf-connecting-ip") ??
    req.headers.get("x-forwarded-for")?.split(",")[0] ?? "").trim();
  if (!raw) return null;
  if (!cachedSalt || Date.now() - cachedSalt.at > 3_600_000) {
    const { data, error } = await admin.rpc("report_ip_salt");
    if (error || typeof data !== "string") return null;
    cachedSalt = { value: data, at: Date.now() };
  }
  return await sha256Hex(`${cachedSalt.value}:${raw}`);
}

/// true = allowed. Fails open: a broken limiter must not take public links down.
async function allowed(admin: SupabaseClient, req: Request): Promise<boolean> {
  try {
    const h = await ipHash(admin, req);
    if (!h) return true;
    const { data, error } = await admin.rpc("report_rate_hit", {
      p_ip_hash: h,
      p_limit: RATE_LIMIT_PER_MIN,
    });
    return error ? true : data !== false;
  } catch {
    return true;
  }
}

Deno.serve(async (req: Request) => {
  if (req.method !== "GET" && req.method !== "HEAD") {
    return text("Method not allowed", 405, { Allow: "GET, HEAD" });
  }
  const segs = new URL(req.url).pathname.split("/").filter(Boolean);
  const at = segs.lastIndexOf("r");
  const rest = at >= 0 ? segs.slice(at + 1) : segs;

  const admin = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  try {
    if (!(await allowed(admin, req))) {
      return text("Too many requests. Try again in a minute.", 429, { "Retry-After": "60" });
    }

    // ---- verify: /r/verify/<code>
    if (rest[0] === "verify" && rest.length === 2) {
      const { data, error } = await admin.rpc("report_for_code", { p_code: rest[1] });
      if (error) throw new Error("report_for_code_failed");
      if (!data) return json({ error: "not_found" }, 404);
      const out: Record<string, unknown> = {
        code: `KS-${data.code}`,
        status: data.status,
        issued_on: data.issued_on,
      };
      if (data.status === "active") {
        out.pages = data.pages ?? null;
        out.city = data.city ?? null; // city and state only, never the street
        out.state = data.state ?? null;
      }
      return json(out);
    }

    // ---- link: /r/<token>
    if (rest.length !== 1 || !TOKEN_RE.test(rest[0])) return text("Not found", 404);
    const { data, error } = await admin.rpc("report_for_link", { p_token: rest[0] });
    if (error) throw new Error("report_for_link_failed");
    if (!data) return text("Not found", 404);
    if (data.status === "gone") return text("This report link has been turned off or has expired.", 410);
    if (data.status !== "active") return text("This report is not ready yet.", 404);

    const file = await admin.storage.from("reports").download(String(data.pdf_path));
    if (file.error || !file.data) throw new Error("pdf_download_failed");

    // Count a view for real GETs only (not HEAD, not link-preview bots).
    const ua = req.headers.get("user-agent") ?? "";
    if (req.method === "GET" && !BOT_UA.test(ua)) {
      const { error: vErr } = await admin.rpc("record_report_view", { p_id: data.id });
      if (vErr) await captureError(new Error("record_report_view_failed"), { fn: "r" });
    }

    return new Response(req.method === "HEAD" ? null : file.data.stream(), {
      status: 200,
      headers: {
        ...BASE_HEADERS,
        "Content-Type": "application/pdf",
        "Content-Disposition": `inline; filename="${String(data.file_name).replace(/[^A-Za-z0-9._-]/g, "-")}"`,
        "Content-Length": String(file.data.size),
      },
    });
  } catch (e) {
    // Sanitised: the message is one of our own constants, no ids or paths.
    await captureError(e, { fn: "r" });
    return text("Something went wrong.", 500);
  }
});
