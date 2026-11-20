// process-document-ocr: reads a document with Claude and either saves its
// text (stored document) or returns form suggestions (fresh scan).
//
// Auth: the user's Supabase JWT (verify_jwt = true).
//
// Mode A, stored document (called after upload and renewal, fire-and-forget):
//   POST {document_id}
//   Reads documents/<file_path> (owner only), saves ocr_text and sets
//   ocr_status 'complete' (or 'failed'). Never changes fields the user typed.
//   200 {status: "complete", ...suggestions} | 404 not_found | 413 too_large
//
// Mode B, scan in progress (the reading card):
//   POST {pages: [{data: <base64>, media_type: "image/jpeg"|"image/png"|"application/pdf"}]}
//   200 {text_summary, name, category, expiration_date, expiration_page,
//        brand, model, serial}   (any field may be null; nothing is saved)
//
// Errors: 400 bad_request · 401 unauthorized · 413 too_large · 502 read_failed
// No document text, names or numbers are ever logged.

import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { encodeBase64 } from "jsr:@std/encoding@1/base64";
import Anthropic from "npm:@anthropic-ai/sdk@1.11.0";
import { zodOutputFormat } from "npm:@anthropic-ai/sdk@1.11.0/helpers/zod";
import { z } from "npm:zod@4.6.7";
import { captureError } from "../_shared/sentry.ts";

const MODEL = "claude-haiku-5-5";
const MAX_BYTES = 20 * 1024 * 1024; // whole request to the model, before base64
const MAX_PAGES = 10;
const MAX_TEXT = 60_000; // characters kept in documents.ocr_text

// The six system document categories (document_categories where is_system).
const CATEGORIES = [
  "Ownership Documents", "Insurance", "Warranties & Manuals",
  "Maintenance Records", "Permits & Compliance", "Financial Documents",
] as const;

const Reading = z.object({
  text: z.string(),
  text_summary: z.string().nullable(),
  name: z.string().nullable(),
  category: z.enum(CATEGORIES).nullable(),
  expiration_date: z.string().nullable(),
  expiration_page: z.number().int().nullable(),
  brand: z.string().nullable(),
  model: z.string().nullable(),
  serial: z.string().nullable(),
});
type ReadingT = z.infer<typeof Reading>;

const Body = z.union([
  z.object({ document_id: z.string().uuid() }),
  z.object({
    pages: z.array(z.object({
      data: z.string().min(1),
      media_type: z.enum(["image/jpeg", "image/png", "image/webp", "application/pdf"]),
    })).min(1).max(MAX_PAGES),
  }),
]);

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

const SYSTEM =
  "You read home documents for a home-records app: warranties, manuals, insurance policies, " +
  "receipts, invoices, permits, deeds, statements. Transcribe the readable text into `text` " +
  "(plain text, reading order, pages separated by a blank line; skip boilerplate legal fine print " +
  "after the first paragraph of it). Then fill the other fields only from what the document says; " +
  "use null when it does not say. `text_summary` is one short line like " +
  "\"Carrier · Limited Warranty Certificate\". `name` is a short, specific document name a homeowner " +
  "would use (\"Carrier furnace warranty\"). `expiration_date` is YYYY-MM-DD for when coverage, the " +
  "policy, permit or warranty ends (not the issue or purchase date), and `expiration_page` the " +
  "1-based page it appears on. `brand`, `model`, `serial` describe the product the document covers.";

const anthropic = new Anthropic(); // ANTHROPIC_API_KEY

type Block = Anthropic.ImageBlockParam | Anthropic.DocumentBlockParam;

function block(data: string, mediaType: string): Block {
  return mediaType === "application/pdf"
    ? { type: "document", source: { type: "base64", media_type: "application/pdf", data } }
    : { type: "image", source: { type: "base64", media_type: mediaType as "image/jpeg", data } };
}

async function read(blocks: Block[]): Promise<ReadingT | null> {
  const response = await anthropic.messages.parse({
    model: MODEL,
    max_tokens: 16000,
    output_config: { effort: "low", format: zodOutputFormat(Reading) },
    system: SYSTEM,
    messages: [{ role: "user", content: [...blocks, { type: "text", text: "Read this document." }] }],
  });
  if (response.stop_reason === "refusal") return null;
  return response.parsed_output ?? null;
}

/** Keeps a date only when it is a real YYYY-MM-DD. */
function cleanDate(s: string | null): string | null {
  if (!s || !/^\d{4}-\d{2}-\d{2}$/.test(s)) return null;
  return Number.isNaN(Date.parse(`${s}T00:00:00Z`)) ? null : s;
}

function suggestions(r: ReadingT) {
  return {
    text_summary: r.text_summary, name: r.name, category: r.category,
    expiration_date: cleanDate(r.expiration_date),
    expiration_page: r.expiration_page && r.expiration_page > 0 ? r.expiration_page : null,
    brand: r.brand, model: r.model, serial: r.serial,
  };
}

async function readStored(
  admin: SupabaseClient,
  asUser: SupabaseClient,
  uid: string,
  documentId: string,
): Promise<Response> {
  const { data: doc } = await admin.from("documents")
    .select("id, user_id, file_path, mime_type, deleted_at")
    .eq("id", documentId).maybeSingle();
  if (!doc || doc.user_id !== uid || doc.deleted_at) return json({ error: "not_found" }, 404);

  const fail = async (code: string, status: number) => {
    await admin.from("documents").update({ ocr_status: "failed" }).eq("id", documentId);
    return json({ error: code }, status);
  };

  // file_path is client-written: accept only plain segments under the
  // caller's own folder (no "..", ".", empty, backslash or encoded slashes).
  const path = String(doc.file_path);
  const segs = path.split("/");
  if (
    segs.length < 2 || segs[0] !== uid ||
    segs.some((s) => s === "" || s === "." || s === "..") ||
    path.includes("\\") || /%2e|%2f|%5c/i.test(path)
  ) return fail("not_found", 404);
  const mime = String(doc.mime_type ?? "");
  const media = mime === "application/pdf" || mime.startsWith("image/") ? mime : null;
  if (!media || !["application/pdf", "image/jpeg", "image/png", "image/webp"].includes(media)) {
    return fail("unsupported_type", 400);
  }
  // Download as the user, so storage RLS ({uid}/... only) also decides.
  const file = await asUser.storage.from("documents").download(path);
  if (file.error || !file.data) return fail("read_failed", 502);
  if (file.data.size > MAX_BYTES) return fail("too_large", 413);

  await admin.from("documents").update({ ocr_status: "processing" }).eq("id", documentId);
  let reading: ReadingT | null;
  try {
    reading = await read([block(encodeBase64(new Uint8Array(await file.data.arrayBuffer())), media)]);
  } catch (err) {
    await admin.from("documents").update({ ocr_status: "failed" }).eq("id", documentId);
    throw err;
  }
  if (!reading) return fail("read_failed", 502);

  const { error } = await admin.from("documents").update({
    ocr_text: reading.text.slice(0, MAX_TEXT),
    ocr_status: "complete",
  }).eq("id", documentId);
  if (error) throw new Error("documents_update_failed");
  return json({ status: "complete", ...suggestions(reading) });
}

async function readScan(pages: { data: string; media_type: string }[]): Promise<Response> {
  const bytes = pages.reduce((n, p) => n + Math.floor(p.data.length * 3 / 4), 0);
  if (bytes > MAX_BYTES) return json({ error: "too_large" }, 413);
  const reading = await read(pages.map((p) => block(p.data, p.media_type)));
  if (!reading) return json({ error: "read_failed" }, 502);
  return json(suggestions(reading));
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  try {
    const admin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false } },
    );
    const token = req.headers.get("Authorization")?.replace("Bearer ", "");
    const { data: { user }, error: authError } = await admin.auth.getUser(token);
    if (authError || !user) return json({ error: "unauthorized" }, 401);

    const parsed = Body.safeParse(await req.json().catch(() => null));
    if (!parsed.success) return json({ error: "bad_request" }, 400);
    // A client scoped to the caller's JWT, for the storage download.
    const asUser = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      { auth: { persistSession: false }, global: { headers: { Authorization: `Bearer ${token}` } } },
    );
    return "document_id" in parsed.data
      ? await readStored(admin, asUser, user.id, parsed.data.document_id)
      : await readScan(parsed.data.pages);
  } catch (err) {
    if (err instanceof Anthropic.RateLimitError) return json({ error: "busy" }, 503);
    if (err instanceof Anthropic.APIError) {
      console.error(`process-document-ocr: Anthropic API error ${err.status}`);
      await captureError(err, { fn: "process-document-ocr", status: err.status ?? 0 });
      return json({ error: "read_failed" }, 502);
    }
    console.error("process-document-ocr: failed");
    await captureError(err, { fn: "process-document-ocr" });
    return json({ error: "internal_error" }, 500);
  }
});
