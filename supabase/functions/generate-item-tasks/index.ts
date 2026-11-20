// generate-item-tasks: suggests up to 3 maintenance tasks for a newly added
// system or appliance. Premium only (checked here as well as in the app).
//
// Request:  POST {name, brand?, modelNumber?, category, formType: "system"|"appliance"}
//           with the user's Supabase JWT (verify_jwt = true).
// Response: 200 SuggestedTask[] (camelCase, at most 3)
//           401 unauthenticated · 403 {error: "premium_required"} · 400 bad input
//           502 the model declined or returned nothing usable · 500 other errors
//
// Structured outputs guarantee the shape, and every enum value matches the
// database enums, so the app can insert the suggestions as-is.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import Anthropic from "npm:@anthropic-ai/sdk@1.11.0";
import { zodOutputFormat } from "npm:@anthropic-ai/sdk@1.11.0/helpers/zod";
import { z } from "npm:zod@4.6.7";
import { captureError } from "../_shared/sentry.ts";

const MODEL = "claude-haiku-5-5";
const MAX_FIELD = 120;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

// Values mirror the Postgres enums recurrence_type, task_priority, diy_or_pro.
const Task = z.object({
  name: z.string(),
  description: z.string(),
  recurrence: z.enum(["none", "monthly", "quarterly", "biannual", "annual"]),
  priority: z.enum(["low", "medium", "high", "critical"]),
  diyOrPro: z.enum(["diy", "either", "professional"]),
  estimatedMinutes: z.number().int(),
});
const Suggestions = z.object({ tasks: z.array(Task) });

const Request = z.object({
  name: z.string().trim().min(1).max(MAX_FIELD),
  brand: z.string().trim().max(MAX_FIELD).nullish(),
  modelNumber: z.string().trim().max(MAX_FIELD).nullish(),
  category: z.string().trim().min(1).max(40),
  formType: z.enum(["system", "appliance"]),
});

const anthropic = new Anthropic(); // reads ANTHROPIC_API_KEY

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  try {
    // ── Auth + Premium ─────────────────────────────────────────────────────
    const admin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false } },
    );
    const token = req.headers.get("Authorization")?.replace("Bearer ", "");
    const { data: { user }, error: authError } = await admin.auth.getUser(token);
    if (authError || !user) return json({ error: "unauthorized" }, 401);

    const { data: premium, error: premiumError } = await admin.rpc("is_premium", { p_uid: user.id });
    if (premiumError) throw new Error("is_premium_failed");
    if (premium !== true) return json({ error: "premium_required" }, 403);

    // ── Input ──────────────────────────────────────────────────────────────
    const parsed = Request.safeParse(await req.json().catch(() => null));
    if (!parsed.success) return json({ error: "bad_request" }, 400);
    const body = parsed.data;
    const item = [body.brand, body.name, body.modelNumber].filter(Boolean).join(" ");

    // ── Model ──────────────────────────────────────────────────────────────
    const response = await anthropic.messages.parse({
      model: MODEL,
      max_tokens: 2048, // room for brief thinking plus three short tasks
      output_config: { effort: "low", format: zodOutputFormat(Suggestions) },
      system:
        "You suggest recurring home maintenance tasks for homeowners. " +
        "Pick the few tasks that matter most for the specific item; skip generic filler. " +
        "Names are short imperative phrases (\"Replace the air filter\"). " +
        "Descriptions are one or two plain sentences. estimatedMinutes is a realistic whole number.",
      messages: [{
        role: "user",
        content: `Suggest up to 3 maintenance tasks for this home ${body.formType}: ` +
          `"${item}" (category: ${body.category}).`,
      }],
    });

    if (response.stop_reason === "refusal" || !response.parsed_output) {
      console.error(`generate-item-tasks: no usable output (stop_reason=${response.stop_reason})`);
      return json({ error: "generation_failed" }, 502);
    }

    const tasks = response.parsed_output.tasks.slice(0, 3).map((t) => ({
      ...t,
      category: body.category,
      estimatedMinutes: Math.min(Math.max(t.estimatedMinutes, 5), 480),
    }));
    return json(tasks);
  } catch (err) {
    if (err instanceof Anthropic.RateLimitError) {
      return json({ error: "busy" }, 503);
    }
    if (err instanceof Anthropic.APIError) {
      console.error(`generate-item-tasks: Anthropic API error ${err.status}`);
      await captureError(err, { fn: "generate-item-tasks", status: err.status ?? 0 });
      return json({ error: "generation_failed" }, 502);
    }
    console.error("generate-item-tasks: failed");
    await captureError(err, { fn: "generate-item-tasks" });
    return json({ error: "internal_error" }, 500);
  }
});
