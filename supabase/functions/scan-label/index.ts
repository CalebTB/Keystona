import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";
import {
  MAX_BASE64_CHARS,
  normalizeScan,
  parseModelJson,
  unreadableScan,
  validateRequest,
} from "./normalize.ts";
import { promptFor } from "./prompts.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const jsonHeaders = { ...corsHeaders, "Content-Type": "application/json" };

/** JSON envelope around the base64 image (field names, quotes, the prompt). */
const BODY_OVERHEAD_BYTES = 4096;

/** Room for the label facts, `specifications` and `notes`. */
const MAX_OUTPUT_TOKENS = 1024;

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: jsonHeaders });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ── Auth ────────────────────────────────────────────────────────────────
    const authHeader = req.headers.get("Authorization");
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false } },
    );
    const token = authHeader?.replace("Bearer ", "");
    const { data: { user }, error: authError } = await supabase.auth.getUser(
      token,
    );
    if (authError || !user) {
      return new Response("Unauthorized", { status: 401, headers: corsHeaders });
    }

    // ── Validate request ─────────────────────────────────────────────────────
    // Refuse an oversized body before reading it.
    const declared = Number(req.headers.get("content-length") ?? "0");
    if (declared > MAX_BASE64_CHARS + BODY_OVERHEAD_BYTES) {
      return json({ error: "Image is too large" }, 413);
    }

    let body: unknown;
    try {
      body = await req.json();
    } catch {
      return json({ error: "Request body must be JSON" }, 400);
    }
    const check = validateRequest(body);
    if (!check.ok) return json({ error: check.error }, check.status);
    const { imageBase64, mimeType, formType } = check.request;

    // ── Call Claude Vision ───────────────────────────────────────────────────
    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicKey) {
      return json({ error: "ANTHROPIC_API_KEY not configured" }, 500);
    }

    const claudeRes = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": anthropicKey,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-opus-4-8",
        max_tokens: MAX_OUTPUT_TOKENS,
        messages: [
          {
            role: "user",
            content: [
              {
                type: "image",
                source: {
                  type: "base64",
                  media_type: mimeType,
                  data: imageBase64,
                },
              },
              { type: "text", text: promptFor(formType) },
            ],
          },
        ],
      }),
    });

    if (!claudeRes.ok) {
      const err = await claudeRes.text();
      console.error("Claude API error:", err);
      return json({ error: "Vision API error" }, 502);
    }

    const claudeData = await claudeRes.json();
    const rawText: string = claudeData.content?.[0]?.text ?? "{}";

    // ── Normalize ────────────────────────────────────────────────────────────
    const parsed = parseModelJson(rawText);
    if (parsed === null) {
      // The app shows its normal "couldn't read that label" path. A fresh
      // Error carries no label text (a SyntaxError message quotes the input).
      await captureError(new Error("scan-label: model output was not JSON"), {
        fn: "scan-label",
        reason: "unparseable_model_output",
      });
      return json(unreadableScan(formType));
    }
    return json(normalizeScan(parsed, formType));
  } catch (err) {
    console.error("scan-label error:", err);
    await captureError(err, { fn: "scan-label" });
    return json({ error: "Internal server error" }, 500);
  }
});
