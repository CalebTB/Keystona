// Shared plumbing for the seed: env, admin client, dates, uploads, reset.

import { createClient } from "@supabase/supabase-js";
import { randomUUID } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

export const ROOT = dirname(dirname(fileURLToPath(import.meta.url)));
export const IMAGES = join(ROOT, "assets", "images");

/** Reads supabase/seed/.env into process.env (no dependency needed). */
export function loadEnv() {
  const file = join(ROOT, ".env");
  if (!existsSync(file)) throw new Error("Missing supabase/seed/.env (copy .env.example).");
  for (const line of readFileSync(file, "utf8").split("\n")) {
    const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*)\s*$/);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
  for (const k of ["SUPABASE_URL", "SUPABASE_SERVICE_ROLE_KEY", "SEED_PASSWORD"]) {
    if (!process.env[k]) throw new Error(`supabase/seed/.env is missing ${k}.`);
  }
}

export function adminClient() {
  return createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export const uuid = () => randomUUID();

// ---------------------------------------------------------------- dates
const DAY = 86_400_000;
/** `YYYY-MM-DD`, [offset] days from today (negative = past). */
export const day = (offset = 0) => new Date(Date.now() + offset * DAY).toISOString().split("T")[0];
/** ISO timestamp [offset] days from now. */
export const at = (offset = 0) => new Date(Date.now() + offset * DAY).toISOString();
export const yearsAgo = (y) => day(-Math.round(y * 365));

// ---------------------------------------------------------------- inserts
/** Inserts [rows] into [table] and returns them (with ids). Throws with context. */
export async function insert(db, table, rows) {
  const list = Array.isArray(rows) ? rows : [rows];
  if (list.length === 0) return [];
  const out = [];
  for (let i = 0; i < list.length; i += 500) {
    const { data, error } = await db.from(table)
      .insert(list.slice(i, i + 500), { defaultToNull: false }) // missing keys use column defaults
      .select();
    if (error) throw new Error(`insert ${table}: ${error.message} (${error.details ?? ""})`);
    out.push(...data);
  }
  return Array.isArray(rows) ? out : out[0];
}

// ---------------------------------------------------------------- storage
const imageCache = new Map();
export function imageBytes(slot, thumb = false) {
  const key = `${thumb ? "thumb_" : ""}${slot}`;
  if (!imageCache.has(key)) {
    const file = join(IMAGES, `${key}.jpg`);
    if (!existsSync(file)) throw new Error(`Missing seed image ${key}.jpg (run fetch_images.mjs).`);
    imageCache.set(key, readFileSync(file));
  }
  return imageCache.get(key);
}

export async function upload(db, bucket, path, bytes, contentType = "image/jpeg") {
  const { error } = await db.storage.from(bucket).upload(path, bytes, { contentType, upsert: true });
  if (error) throw new Error(`upload ${bucket}/${path}: ${error.message}`);
  return path;
}

// ---------------------------------------------------------------- reset
async function listAll(db, bucket, prefix = "") {
  const files = [];
  for (let offset = 0; ; offset += 1000) {
    const { data, error } = await db.storage.from(bucket).list(prefix, { limit: 1000, offset });
    if (error) throw new Error(`list ${bucket}/${prefix}: ${error.message}`);
    for (const e of data) {
      const path = prefix ? `${prefix}/${e.name}` : e.name;
      if (e.id === null) files.push(...(await listAll(db, bucket, path))); // folder
      else files.push(path);
    }
    if (data.length < 1000) break;
  }
  return files;
}

/** Tables whose user_id FK to auth.users is NO ACTION: cleared before deleteUser. */
const NO_ACTION_USER_TABLES = [
  "project_contractor_payments", "project_budget_items", "project_budget_categories",
  "project_trips", "project_photo_pairs", "project_steps", "project_journal_notes",
  "project_contractors", "project_photos",
];

/** Deletes EVERY auth user and every object in every bucket. */
export async function resetAll(db, log) {
  const { data: buckets, error: bErr } = await db.storage.listBuckets();
  if (bErr) throw new Error(`listBuckets: ${bErr.message}`);
  for (const b of buckets) {
    const files = await listAll(db, b.id);
    for (let i = 0; i < files.length; i += 100) {
      const { error } = await db.storage.from(b.id).remove(files.slice(i, i + 100));
      if (error) throw new Error(`remove ${b.id}: ${error.message}`);
    }
    log(`storage ${b.id}: removed ${files.length}`);
  }
  const users = [];
  for (let page = 1; ; page++) {
    const { data, error } = await db.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) throw new Error(`listUsers: ${error.message}`);
    users.push(...data.users);
    if (data.users.length < 1000) break;
  }
  for (const u of users) {
    await db.from("home_reports").delete().eq("user_id", u.id);
    await db.from("properties").delete().eq("user_id", u.id); // cascades most rows
    for (const t of NO_ACTION_USER_TABLES) {
      const { error } = await db.from(t).delete().eq("user_id", u.id);
      if (error) throw new Error(`clear ${t}: ${error.message}`);
    }
    await db.from("project_documents").delete().eq("linked_by", u.id);
    await db.from("projects").delete().eq("user_id", u.id);
    const { error } = await db.auth.admin.deleteUser(u.id);
    if (error) throw new Error(`deleteUser ${u.email}: ${error.message}`);
    log(`deleted ${u.email}`);
  }
  await db.from("report_rate_limits").delete().neq("ip_hash", "");
  return users.length;
}
