// emergency-hub-sync: one bundled payload of everything the Emergency screens
// need offline, for the caller's property. The app caches it in SQLite.
//
// Request: POST (no body needed). Header: Authorization: Bearer <user JWT>.
// Response 200:
// {
//   "synced_at": ISO timestamp,
//   "property": { "id": uuid, "address_line1": string } | null,
//   "shutoffs": [utility_shutoffs rows],
//   "local_shutoffs": [shutoff_local rows],
//   "photos": [shutoff_photos rows, each with "signed_url": string | null],
//   "contacts": [emergency_contacts rows],
//   "insurance": [insurance_info rows, deleted_at IS NULL]
// }
// A user without a property gets "property": null and empty arrays.
//
// Rows are read with the caller's JWT, so RLS stays the authority. Nothing is
// logged: names, phones, addresses and policy numbers are PII.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { captureError } from "../_shared/sentry.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};
const jsonHeaders = { ...corsHeaders, "Content-Type": "application/json" };

const PHOTO_BUCKET = "emergency-photos";
/** Signed photo URLs stay valid this long (seconds). */
const SIGNED_URL_SECONDS = 3600;

// Explicit columns (never select *). Keep in sync with EmergencyColumns.
const SHUTOFF_COLUMNS =
  "id, property_id, user_id, utility_type, location_description, " +
  "is_complete, valve_type, turn_direction, gas_company_phone, " +
  "main_breaker_location, main_breaker_amperage, circuit_directory, " +
  "tools_required, special_instructions, steps, company_name, " +
  "company_phone, last_verified_at, created_at, updated_at";
const LOCAL_COLUMNS =
  "id, shutoff_id, property_id, user_id, label, location_description, " +
  "handle_type, turn_direction, notes, created_at, updated_at";
const PHOTO_COLUMNS =
  "id, shutoff_id, local_id, user_id, file_path, thumbnail_path, " +
  "photo_type, caption, file_size_bytes, created_at";
const CONTACT_COLUMNS =
  "id, property_id, user_id, name, company_name, category, " +
  "phone_primary, phone_secondary, email, available_hours, " +
  "is_24x7, is_favorite, notes, times_used, created_at, updated_at";
const INSURANCE_COLUMNS =
  "id, property_id, user_id, policy_type, carrier, policy_number, " +
  "coverage_amount, deductible, premium_annual, premium_frequency, " +
  "agent_name, agent_phone, agent_email, claims_phone, effective_date, " +
  "expiration_date, linked_document_id, renewal_reminder_days, " +
  "wind_deductible_pct, warranty_covers, service_fee, " +
  "created_at, updated_at, deleted_at";

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: jsonHeaders });
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // ── Auth: verify the token before anything else ──────────────────────────
    const authHeader = req.headers.get("Authorization");
    const token = authHeader?.replace("Bearer ", "");
    if (!authHeader || !token) {
      return new Response("Unauthorized", { status: 401, headers: corsHeaders });
    }
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        auth: { persistSession: false },
        global: { headers: { Authorization: authHeader } },
      },
    );
    const { data: { user }, error: authError } = await supabase.auth.getUser(
      token,
    );
    if (authError || !user) {
      return new Response("Unauthorized", { status: 401, headers: corsHeaders });
    }

    // ── The caller's property ────────────────────────────────────────────────
    const { data: property, error: propertyError } = await supabase
      .from("properties")
      .select("id, address_line1")
      .eq("user_id", user.id)
      .is("deleted_at", null)
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();
    if (propertyError) throw propertyError;

    const syncedAt = new Date().toISOString();
    if (!property) {
      return json({
        synced_at: syncedAt,
        property: null,
        shutoffs: [],
        local_shutoffs: [],
        photos: [],
        contacts: [],
        insurance: [],
      });
    }
    const propertyId = property.id as string;

    // ── Everything else, filtered by property first ──────────────────────────
    const [shutoffs, locals, contacts, insurance] = await Promise.all([
      supabase.from("utility_shutoffs").select(SHUTOFF_COLUMNS)
        .eq("property_id", propertyId).order("utility_type"),
      supabase.from("shutoff_local").select(LOCAL_COLUMNS)
        .eq("property_id", propertyId).order("created_at"),
      supabase.from("emergency_contacts").select(CONTACT_COLUMNS)
        .eq("property_id", propertyId)
        .order("is_favorite", { ascending: false })
        .order("category").order("name"),
      supabase.from("insurance_info").select(INSURANCE_COLUMNS)
        .eq("property_id", propertyId).is("deleted_at", null)
        .order("policy_type"),
    ]);
    for (const r of [shutoffs, locals, contacts, insurance]) {
      if (r.error) throw r.error;
    }

    const shutoffIds = (shutoffs.data ?? []).map((s) => s.id as string);
    let photoRows: Array<Record<string, unknown>> = [];
    if (shutoffIds.length > 0) {
      const photos = await supabase.from("shutoff_photos")
        .select(PHOTO_COLUMNS).in("shutoff_id", shutoffIds)
        .order("created_at");
      if (photos.error) throw photos.error;
      photoRows = photos.data ?? [];
    }

    // ── Signed URLs for the photo files (the app downloads them once) ────────
    const urlByPath = new Map<string, string>();
    const paths = photoRows.map((p) => p.file_path as string);
    if (paths.length > 0) {
      const { data: signed } = await supabase.storage
        .from(PHOTO_BUCKET)
        .createSignedUrls(paths, SIGNED_URL_SECONDS);
      for (const s of signed ?? []) {
        if (s.path && s.signedUrl) urlByPath.set(s.path, s.signedUrl);
      }
    }

    return json({
      synced_at: syncedAt,
      property: { id: propertyId, address_line1: property.address_line1 },
      shutoffs: shutoffs.data ?? [],
      local_shutoffs: locals.data ?? [],
      photos: photoRows.map((p) => ({
        ...p,
        signed_url: urlByPath.get(p.file_path as string) ?? null,
      })),
      contacts: contacts.data ?? [],
      insurance: insurance.data ?? [],
    });
  } catch (err) {
    // The error object can echo column values, so only the fact is logged.
    console.error("emergency-hub-sync failed");
    await captureError(err, { fn: "emergency-hub-sync" });
    return json({ error: "Internal server error" }, 500);
  }
});
