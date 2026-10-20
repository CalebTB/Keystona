// Pure helpers for scan-label: request validation and normalization of the
// model's output. No network, no Deno-only imports, so `deno test` (and any
// other runtime) can load this file on its own.

export type FormType = "system" | "appliance";
export type Level = "high" | "medium" | "low";

export const ALLOWED_MIME_TYPES = [
  "image/jpeg",
  "image/png",
  "image/heic",
  "image/webp",
] as const;
export const ALLOWED_FORM_TYPES: readonly FormType[] = ["system", "appliance"];

/** Largest accepted `imageBase64`, in characters (about 6 MB of image bytes). */
export const MAX_BASE64_CHARS = 8 * 1024 * 1024;

export const SYSTEM_CATEGORIES = [
  "hvac",
  "plumbing",
  "electrical",
  "roofing",
  "foundation",
  "siding",
  "windows_doors",
  "insulation",
  "garage",
  "other",
] as const;
export const APPLIANCE_CATEGORIES = [
  "kitchen",
  "laundry",
  "climate",
  "cleaning",
  "outdoor",
  "bathroom",
  "other",
] as const;

const LEVELS: readonly Level[] = ["high", "medium", "low"];
const MIN_LIFESPAN_YEARS = 1;
const MAX_LIFESPAN_YEARS = 60;
const MIN_YEAR = 1900;
const MAX_SPEC_ENTRIES = 20;
const MAX_SPEC_TEXT = 120;

export interface Confidence {
  brand: Level | null;
  modelNumber: Level | null;
  serialNumber: Level | null;
  manufactureDate: Level | null;
}

export interface ScanBase {
  labelFound: boolean;
  brand: string | null;
  modelNumber: string | null;
  serialNumber: string | null;
  name: string | null;
  manufactureDate: string | null; // "YYYY-MM" or "YYYY"
  estimatedYear: number | null;
  category: string | null;
  estimatedLifespanYears: number | null;
  estimatedReplacementCostUsd: number | null;
  notes: string | null;
  confidence: Confidence | null;
  specifications: Record<string, string> | null;
}

export interface SystemScan extends ScanBase {
  fuelType: string | null;
  outputLabel: string | null;
  filterSize: string | null;
}

export interface ApplianceScan extends ScanBase {
  applianceType: string | null;
  capacity: string | null;
  energyStar: boolean | null;
}

export type ScanResult = SystemScan | ApplianceScan;

// ── Request validation ──────────────────────────────────────────────────────

export interface ValidRequest {
  imageBase64: string;
  mimeType: (typeof ALLOWED_MIME_TYPES)[number];
  formType: FormType;
}

export type RequestCheck =
  | { ok: true; request: ValidRequest }
  | { ok: false; status: 400 | 413; error: string };

/** Checks the parsed JSON body. A missing formType means "system". */
export function validateRequest(body: unknown): RequestCheck {
  const b = isRecord(body) ? body : {};
  const { imageBase64, mimeType, formType } = b;
  if (!imageBase64 || !mimeType) {
    return {
      ok: false,
      status: 400,
      error: "imageBase64 and mimeType are required",
    };
  }
  if (typeof imageBase64 !== "string" || typeof mimeType !== "string") {
    return {
      ok: false,
      status: 400,
      error: "imageBase64 and mimeType must be strings",
    };
  }
  if (!(ALLOWED_MIME_TYPES as readonly string[]).includes(mimeType)) {
    return { ok: false, status: 400, error: "Unsupported mimeType" };
  }
  if (
    formType !== undefined && formType !== null &&
    !(ALLOWED_FORM_TYPES as readonly unknown[]).includes(formType)
  ) {
    return { ok: false, status: 400, error: "Unsupported formType" };
  }
  if (imageBase64.length > MAX_BASE64_CHARS) {
    return { ok: false, status: 413, error: "Image is too large" };
  }
  return {
    ok: true,
    request: {
      imageBase64,
      mimeType: mimeType as ValidRequest["mimeType"],
      formType: (formType ?? "system") as FormType,
    },
  };
}

// ── Model output ────────────────────────────────────────────────────────────

/** Strips markdown fences and parses the model's text. Null when it is not a
 * JSON object. Never throws and never echoes the text. */
export function parseModelJson(text: string): Record<string, unknown> | null {
  const cleaned = text
    .replace(/```json\n?/gi, "")
    .replace(/```\n?/g, "")
    .trim();
  for (const candidate of [cleaned, sliceObject(cleaned)]) {
    if (candidate === null) continue;
    try {
      const value = JSON.parse(candidate);
      if (isRecord(value)) return value;
    } catch {
      // try the next candidate
    }
  }
  return null;
}

function sliceObject(text: string): string | null {
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  return start >= 0 && end > start ? text.slice(start, end + 1) : null;
}

/** What the app gets when the label could not be read at all. */
export function unreadableScan(formType: FormType): ScanResult {
  const base: ScanBase = {
    labelFound: false,
    brand: null,
    modelNumber: null,
    serialNumber: null,
    name: null,
    manufactureDate: null,
    estimatedYear: null,
    category: null,
    estimatedLifespanYears: null,
    estimatedReplacementCostUsd: null,
    notes: null,
    confidence: null,
    specifications: null,
  };
  return formType === "appliance"
    ? { ...base, applianceType: null, capacity: null, energyStar: null }
    : { ...base, fuelType: null, outputLabel: null, filterSize: null };
}

/** Turns whatever the model produced into the response contract. */
export function normalizeScan(
  raw: unknown,
  formType: FormType,
  now: Date = new Date(),
): ScanResult {
  const r = isRecord(raw) ? raw : {};
  const brand = cleanString(r.brand);
  const modelNumber = cleanString(r.modelNumber);
  const serialNumber = cleanString(r.serialNumber);
  const name = cleanString(r.name);
  const manufactureDate = cleanDate(r.manufactureDate);

  const base: ScanBase = {
    labelFound: cleanBool(r.labelFound) ??
      (brand !== null || modelNumber !== null || serialNumber !== null ||
        name !== null),
    brand,
    modelNumber,
    serialNumber,
    name,
    manufactureDate,
    estimatedYear: cleanYear(r.estimatedYear, now),
    category: cleanCategory(r.category, formType),
    estimatedLifespanYears: clampInt(
      toInt(r.estimatedLifespanYears),
      MIN_LIFESPAN_YEARS,
      MAX_LIFESPAN_YEARS,
    ),
    estimatedReplacementCostUsd: clampInt(
      toInt(r.estimatedReplacementCostUsd),
      0,
      Number.MAX_SAFE_INTEGER,
    ),
    notes: cleanString(r.notes),
    confidence: cleanConfidence(r.confidence, {
      brand,
      modelNumber,
      serialNumber,
      manufactureDate,
    }),
    specifications: cleanSpecifications(r.specifications),
  };

  return formType === "appliance"
    ? {
      ...base,
      applianceType: cleanString(r.applianceType),
      capacity: cleanString(r.capacity),
      energyStar: cleanBool(r.energyStar),
    }
    : {
      ...base,
      fuelType: cleanString(r.fuelType),
      outputLabel: cleanString(r.outputLabel),
      filterSize: cleanString(r.filterSize),
    };
}

// ── Coercion helpers ────────────────────────────────────────────────────────

function isRecord(v: unknown): v is Record<string, unknown> {
  return typeof v === "object" && v !== null && !Array.isArray(v);
}

/** Trimmed text; numbers become text; empty, "null" and the rest become null. */
export function cleanString(v: unknown): string | null {
  let s: string;
  if (typeof v === "string") s = v;
  else if (typeof v === "number" && Number.isFinite(v)) s = String(v);
  else return null;
  s = s.trim();
  if (s === "" || s.toLowerCase() === "null") return null;
  return s;
}

/** 13, 13.0, 12.6 and "13" all become an integer; anything else is null. */
export function toInt(v: unknown): number | null {
  if (typeof v === "number") return Number.isFinite(v) ? Math.round(v) : null;
  if (typeof v === "string") {
    const t = v.trim();
    if (/^-?\d+(\.\d+)?$/.test(t)) return Math.round(parseFloat(t));
  }
  return null;
}

function clampInt(v: number | null, min: number, max: number): number | null {
  return v === null ? null : Math.min(max, Math.max(min, v));
}

function cleanYear(v: unknown, now: Date): number | null {
  const y = toInt(v);
  return y !== null && y >= MIN_YEAR && y <= now.getFullYear() + 1 ? y : null;
}

/** "YYYY-MM" or "YYYY"; "MM/YYYY" is converted; anything else is null. */
function cleanDate(v: unknown): string | null {
  const s = cleanString(v);
  if (s === null) return null;
  if (/^\d{4}$/.test(s)) return s;
  const iso = /^(\d{4})-(\d{1,2})/.exec(s);
  if (iso) return monthOrYear(iso[1], iso[2]);
  const us = /^(\d{1,2})\/(\d{4})$/.exec(s);
  if (us) return monthOrYear(us[2], us[1]);
  return null;
}

function monthOrYear(year: string, month: string): string | null {
  const m = parseInt(month, 10);
  if (m >= 1 && m <= 12) return `${year}-${String(m).padStart(2, "0")}`;
  return null;
}

function cleanCategory(v: unknown, formType: FormType): string | null {
  const allowed: readonly string[] = formType === "appliance"
    ? APPLIANCE_CATEGORIES
    : SYSTEM_CATEGORIES;
  const s = cleanString(v)?.toLowerCase();
  if (!s) return null;
  return allowed.includes(s) ? s : "other";
}

/** true/false, "true"/"false", "yes"/"no"; anything else is null. */
export function cleanBool(v: unknown): boolean | null {
  if (typeof v === "boolean") return v;
  if (typeof v === "string") {
    const t = v.trim().toLowerCase();
    if (t === "true" || t === "yes") return true;
    if (t === "false" || t === "no") return false;
  }
  return null;
}

function cleanLevel(v: unknown): Level | null {
  const s = cleanString(v)?.toLowerCase();
  return s && (LEVELS as readonly string[]).includes(s) ? (s as Level) : null;
}

/** A level only makes sense for a value that was read. */
function cleanConfidence(
  v: unknown,
  read: Record<keyof Confidence, string | null>,
): Confidence {
  const c = isRecord(v) ? v : {};
  const level = (key: keyof Confidence) =>
    read[key] === null ? null : cleanLevel(c[key]);
  return {
    brand: level("brand"),
    modelNumber: level("modelNumber"),
    serialNumber: level("serialNumber"),
    manufactureDate: level("manufactureDate"),
  };
}

/** string -> string only; blank keys and values dropped; size capped. */
function cleanSpecifications(v: unknown): Record<string, string> {
  const out: Record<string, string> = {};
  if (!isRecord(v)) return out;
  for (const [key, value] of Object.entries(v)) {
    if (Object.keys(out).length >= MAX_SPEC_ENTRIES) break;
    const k = key.trim();
    const text = typeof value === "boolean"
      ? (value ? "Yes" : "No")
      : cleanString(value);
    if (k === "" || text === null) continue;
    out[k.slice(0, MAX_SPEC_TEXT)] = text.slice(0, MAX_SPEC_TEXT);
  }
  return out;
}
