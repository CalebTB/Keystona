// Turns one persona spec (see personas.mjs) into rows and files.
// Order matters: items before documents and tasks that link to them,
// contacts before projects that hire them.

import { at, day, imageBytes, insert, upload, uuid, yearsAgo } from "./core.mjs";
import { makePdf } from "./pdfs.mjs";

/** Document categories and types, loaded once: name -> ids. */
export async function loadReference(db) {
  const { data, error } = await db.from("document_types")
    .select("id, name, category_id, document_categories(name)");
  if (error) throw new Error(`document_types: ${error.message}`);
  const types = new Map();
  for (const t of data) types.set(t.name, { id: t.id, categoryId: t.category_id, category: t.document_categories.name });
  const { data: buckets } = await db.storage.listBuckets();
  return { types, buckets: new Set(buckets.map((b) => b.id)) };
}

export async function seedAccount(db, ref, { email, password, spec, log }) {
  const { data: created, error } = await db.auth.admin.createUser({
    email, password, email_confirm: true,
    user_metadata: { display_name: spec.profile.display_name },
  });
  if (error) throw new Error(`createUser ${email}: ${error.message}`);
  const uid = created.user.id;

  const profile = { display_name: spec.profile.display_name, timezone: "America/Chicago", ...spec.profile };
  const { error: pErr } = await db.from("profiles").update(profile).eq("id", uid);
  if (pErr) throw new Error(`profile ${email}: ${pErr.message}`);

  const counts = {};
  const tally = (k, n = 1) => (counts[k] = (counts[k] ?? 0) + n);
  if (!spec.property) {
    log(`${email}: no home`);
    return { uid, counts };
  }

  // ---------------------------------------------------------------- property
  const p = spec.property;
  let exterior = null;
  if (p.photo) {
    exterior = await upload(db, "property-photos", `${uid}/${uuid()}.jpg`, imageBytes(p.photo));
    tally("files");
  }
  const { photo: _photo, ...propFields } = p;
  const property = await insert(db, "properties", { user_id: uid, ...propFields, exterior_photo_path: exterior });
  const pid = property.id;
  const base = { property_id: pid, user_id: uid };

  // ---------------------------------------------------------------- systems / appliances
  const items = new Map(); // key -> { id, kind }
  const itemPhoto = async (kind, id, slots) => {
    const rows = [];
    for (const [i, slot] of slots.entries()) {
      const type = slot.startsWith("label") ? "label" : i === 0 ? "unit" : "repair";
      const stamp = Date.now() + i;
      const path = await upload(db, "item-photos", `${uid}/${pid}/${id}/${stamp}_${type}.jpg`, imageBytes(slot));
      const thumb = await upload(db, "item-photos", `${uid}/${pid}/${id}/${stamp}_${type}_thumb.jpg`, imageBytes(slot, true));
      rows.push({ user_id: uid, [kind === "system" ? "system_id" : "appliance_id"]: id, file_path: path, thumbnail_path: thumb, photo_type: type });
      tally("files", 2);
    }
    await insert(db, "item_photos", rows);
  };
  for (const s of spec.systems ?? []) {
    const { key, photos = [], installedYearsAgo, warrantyDays, deleted, ...f } = s;
    const row = await insert(db, "systems", {
      ...base, ...f,
      installation_date: installedYearsAgo == null ? null : yearsAgo(installedYearsAgo),
      warranty_expiration: warrantyDays == null ? null : day(warrantyDays),
      deleted_at: deleted ? at(-2) : null,
    });
    items.set(key, { id: row.id, kind: "system" });
    if (photos.length) await itemPhoto("system", row.id, photos);
    tally("systems");
  }
  for (const a of spec.appliances ?? []) {
    const { key, photos = [], purchasedYearsAgo, warrantyDays, deleted, ...f } = a;
    const row = await insert(db, "appliances", {
      ...base, ...f,
      purchase_date: purchasedYearsAgo == null ? null : yearsAgo(purchasedYearsAgo),
      warranty_expiration: warrantyDays == null ? null : day(warrantyDays),
      deleted_at: deleted ? at(-2) : null,
    });
    items.set(key, { id: row.id, kind: "appliance" });
    if (photos.length) await itemPhoto("appliance", row.id, photos);
    tally("appliances");
  }
  const link = (key, sysCol, appCol) => {
    // Shared task/document lists are reused across personas; a link to an item
    // this persona doesn't have is simply left off.
    const it = key ? items.get(key) : null;
    return it ? { [it.kind === "system" ? sysCol : appCol]: it.id } : {};
  };

  // ---------------------------------------------------------------- documents
  const docs = new Map(); // key -> id
  const docRows = [];
  for (const d of spec.documents ?? []) {
    const type = ref.types.get(d.type);
    if (!type) throw new Error(`unknown document type ${d.type}`);
    let bytes, mime, pages = d.pages ?? 1, ext;
    if (d.image) {
      bytes = imageBytes(d.image); mime = "image/jpeg"; pages = 1; ext = ".jpg";
    } else {
      bytes = await makePdf({
        issuer: d.issuer ?? "Keystona test data", title: d.type,
        facts: [["Document", d.name], ...(d.facts ?? []),
          ...(d.expiresIn == null ? [] : [["Expires", day(d.expiresIn)]])],
        body: d.body ?? [`${d.name}. Seeded test document for ${spec.profile.display_name ?? "a test account"}.`],
        pages,
      });
      mime = "application/pdf"; ext = ".pdf";
    }
    const path = await upload(db, "documents", `${uid}/${pid}/${uuid()}${ext}`, bytes, mime);
    tally("files");
    docRows.push({ key: d.key, row: {
      ...base, name: d.name, category_id: type.categoryId, document_type_id: type.id,
      file_path: path, file_size_bytes: bytes.length, mime_type: mime, page_count: pages,
      ocr_text: d.ocr ?? `${d.name} ${d.issuer ?? ""} ${d.type}`, ocr_status: "complete",
      expiration_date: d.expiresIn == null ? null : day(d.expiresIn),
      notes: d.notes ?? null, tags: d.tags ?? [], metadata: d.metadata ?? {},
      ...link(d.link, "linked_system_id", "linked_appliance_id"),
      created_at: at(-(d.addedDaysAgo ?? 30)),
      deleted_at: d.deleted ? at(-1) : null,
    } });
  }
  const insertedDocs = await insert(db, "documents", docRows.map((r) => r.row));
  insertedDocs.forEach((row, i) => docRows[i].key && docs.set(docRows[i].key, row.id));
  tally("documents", insertedDocs.length);

  // ---------------------------------------------------------------- tasks
  for (const t of spec.tasks ?? []) {
    const { completions = [], skips = [], dueIn, deleted, link: lk, ...f } = t;
    const task = await insert(db, "maintenance_tasks", {
      ...base, category: "interior", recurrence: "none", status: "scheduled",
      task_origin: f.recurrence && f.recurrence !== "none" ? "custom" : "one_time",
      ...f, due_date: day(dueIn ?? 30),
      ...link(lk, "linked_system_id", "linked_appliance_id"),
      deleted_at: deleted ? at(-1) : null,
    });
    tally("tasks");
    if (completions.length) {
      const done = await insert(db, "task_completions", completions.map((c) => ({
        task_id: task.id, user_id: uid, property_id: pid,
        completed_date: day(-c.daysAgo), due_date: day(-(c.daysAgo + (c.late ?? 0))),
        completed_by: c.by ?? "diy", contractor_name: c.contractor ?? null,
        contractor_company: c.company ?? null, service_cost: c.cost ?? null,
        materials_cost: c.materials ?? null, time_spent_minutes: c.minutes ?? null,
        notes: c.notes ?? null, log_to_item_history: c.history ?? false,
      })));
      tally("completions", completions.length);
      // Photos on a completion: [slot, kind] pairs, kind "before" | "after" | null.
      const photoRows = [];
      for (const [i, c] of completions.entries()) {
        for (const [j, [slot, kind]] of (c.photos ?? []).entries()) {
          const name = `${Date.now() + j}_${slot}.jpg`;
          const path = await upload(db, "completion-photos", `${uid}/${pid}/${done[i].id}/${name}`, imageBytes(slot));
          photoRows.push({ completion_id: done[i].id, user_id: uid, file_path: path, kind: kind ?? null });
          tally("files");
        }
      }
      await insert(db, "completion_photos", photoRows);
    }
    if (skips.length) {
      await insert(db, "task_skips", skips.map((s) => ({
        task_id: task.id, property_id: pid, user_id: uid,
        skipped_on: day(-s.daysAgo), due_date: day(-s.daysAgo), reason: s.reason ?? null,
      })));
    }
  }

  // ---------------------------------------------------------------- service log
  if (spec.serviceLog?.length) {
    await insert(db, "item_service_log", spec.serviceLog.map((e) => ({
      ...base, kind: e.kind ?? "service", service_date: day(-e.daysAgo), title: e.title,
      provider: e.provider ?? null, cost: e.cost ?? null, note: e.note ?? null,
      under_warranty: e.underWarranty ?? false, document_id: e.doc ? docs.get(e.doc) : null,
      ...link(e.item, "system_id", "appliance_id"),
    })));
  }

  // ---------------------------------------------------------------- emergency
  const contacts = new Map();
  for (const c of spec.contacts ?? []) {
    const { key, ...f } = c;
    const row = await insert(db, "emergency_contacts", { ...base, ...f });
    if (key) contacts.set(key, row.id);
    tally("contacts");
  }
  for (const s of spec.shutoffs ?? []) {
    const { photos = [], ...f } = s;
    const row = await insert(db, "utility_shutoffs", { ...base, last_verified_at: f.is_complete ? at(-20) : null, ...f });
    const rows = [];
    for (const [i, slot] of photos.entries()) {
      const id = uuid();
      const path = await upload(db, "emergency-photos", `${uid}/${row.id}/${id}.jpg`, imageBytes(slot));
      const thumb = await upload(db, "emergency-photos", `${uid}/${row.id}/${id}_thumb.jpg`, imageBytes(slot, true));
      const type = f.utility_type === "electrical" ? "panel" : i === 0 ? "wide" : "closeup";
      rows.push({ shutoff_id: row.id, user_id: uid, file_path: path, thumbnail_path: thumb, photo_type: type, file_size_bytes: imageBytes(slot).length });
      tally("files", 2);
    }
    await insert(db, "shutoff_photos", rows);
    tally("shutoffs");
  }
  for (const ins of spec.insurance ?? []) {
    const { expiresIn, effectiveDaysAgo, doc, deleted, ...f } = ins;
    await insert(db, "insurance_info", {
      ...base, ...f,
      expiration_date: expiresIn == null ? null : day(expiresIn),
      effective_date: effectiveDaysAgo == null ? null : day(-effectiveDaysAgo),
      linked_document_id: doc ? docs.get(doc) : null,
      deleted_at: deleted ? at(-1) : null,
    });
  }

  // ---------------------------------------------------------------- projects
  for (const pr of spec.projects ?? []) {
    const {
      phases = [], items: budget = [], contractors = [], photos = [], pairs = [], notes = [],
      steps = [], trips = [], docLinks = [], cover, startIn, endIn, plannedStartIn, plannedEndIn,
      deleted, linkItem, ...f
    } = pr;
    const project = await insert(db, "projects", {
      ...base, status: "planning", project_kind: "renovation", ...f,
      actual_start_date: startIn == null ? null : day(startIn),
      actual_end_date: endIn == null ? null : day(endIn),
      planned_start_date: plannedStartIn == null ? null : day(plannedStartIn),
      planned_end_date: plannedEndIn == null ? null : day(plannedEndIn),
      ...link(linkItem, "system_id", "appliance_id"),
      deleted_at: deleted ? at(-1) : null,
    });
    const prId = project.id;
    const pbase = { project_id: prId, user_id: uid };
    tally("projects");

    const phaseRows = await insert(db, "project_phases", phases.map((ph, i) => ({
      ...pbase, sort_order: i, status: "planning", ...ph,
    })));
    if (budget.length) {
      await insert(db, "project_budget_items", budget.map((b) => ({
        ...pbase, category: "materials", ...b,
        // NOT NULL with a default: only send it when there is a date.
        ...(b.purchased_on || b.is_paid ? { purchased_on: b.purchased_on ?? day(-20) } : {}),
      })));
    }
    for (const c of contractors) {
      const { contact, payments = [], ...cf } = c;
      const pc = await insert(db, "project_contractors", { ...pbase, contact_id: contacts.get(contact), ...cf });
      if (payments.length) {
        await insert(db, "project_contractor_payments", payments.map((pay) => ({
          ...pbase, project_contractor_id: pc.id, label: pay.label, amount: pay.amount,
          due_on: pay.dueIn == null ? null : day(pay.dueIn), paid_on: pay.paidDaysAgo == null ? null : day(-pay.paidDaysAgo),
        })));
      }
    }
    const photoRows = [];
    for (const [i, ph] of photos.entries()) {
      const id = uuid();
      const folder = `${uid}/${pid}/${prId}`;
      const path = await upload(db, "project-photos", `${folder}/${id}.jpg`, imageBytes(ph.slot));
      const thumb = await upload(db, "project-photos", `${folder}/thumb_${id}.jpg`, imageBytes(ph.slot, true));
      photoRows.push({
        ...pbase, photo_type: ph.type ?? "progress", storage_path: path, thumbnail_path: thumb,
        caption: ph.caption ?? null, room_tag: ph.room ?? null, sort_order: i,
        phase_id: ph.phase == null ? null : phaseRows[ph.phase]?.id ?? null,
        taken_at: at(-(ph.daysAgo ?? 10)),
      });
      tally("files", 2);
    }
    const insertedPhotos = await insert(db, "project_photos", photoRows);
    if (pairs.length) {
      await insert(db, "project_photo_pairs", pairs.map(([b, a, name]) => ({
        ...pbase, before_photo_id: insertedPhotos[b].id, after_photo_id: insertedPhotos[a].id, name: name ?? null,
      })));
    }
    if (cover != null && insertedPhotos[cover]) {
      await db.from("projects").update({ cover_photo_path: insertedPhotos[cover].storage_path }).eq("id", prId);
    }
    if (notes.length) {
      await insert(db, "project_journal_notes", notes.map(({ daysAgo, ...n }) => ({
        ...pbase, note_kind: "note", ...n, note_date: day(-(daysAgo ?? 5)),
      })));
    }
    if (steps.length) {
      await insert(db, "project_steps", steps.map((s) => ({
        ...pbase, title: s.title, kind: s.kind ?? "todo",
        due_date: s.dueIn == null ? null : day(s.dueIn), done_at: s.done ? at(-3) : null,
      })));
    }
    for (const tr of trips) {
      await insert(db, "project_trips", { ...pbase, vendor: tr.vendor, purchased_on: day(-(tr.daysAgo ?? 10)) });
    }
    if (docLinks.length) {
      await insert(db, "project_documents", docLinks.map((l) => ({
        project_id: prId, document_id: docs.get(l.doc), linked_by: uid, link_type: l.type ?? "general",
      })));
    }
  }

  log(`${email}: ${Object.entries(counts).map(([k, v]) => `${v} ${k}`).join(", ")}`);
  return { uid, counts };
}
