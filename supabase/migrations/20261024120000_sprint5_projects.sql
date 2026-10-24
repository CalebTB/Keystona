-- Sprint 5 (Projects): ownership checks on every foreign id a project row can
-- carry, plus the storage the Aurora kit needs.
--
-- Security: the child-table ALL policies only proved that the PROJECT is the
-- caller's. Nothing proved that phase_id, document ids, contact_id or
-- storage_path belonged to the same project/owner, and projects.property_id
-- was never checked. check_project_refs() (SECURITY INVOKER, so RLS also
-- applies to its lookups) is attached to every table that holds such ids.
--
-- Soft delete: the project tables' policies do not filter on a row's own
-- deleted_at, so a plain UPDATE of deleted_at (and of NULL to restore) works
-- without RPCs. A deleted PROJECT hides its children, because every child
-- policy requires projects.deleted_at IS NULL.

-- ── Enum values (cannot be used in this transaction) ────────────────────────
ALTER TYPE budget_category ADD VALUE IF NOT EXISTS 'contingency';
ALTER TYPE budget_category ADD VALUE IF NOT EXISTS 'flooring';

-- ── New columns on existing tables ──────────────────────────────────────────
ALTER TABLE projects
  ADD COLUMN project_kind     TEXT CHECK (project_kind IN
    ('renovation', 'repair', 'upgrade', 'outdoor', 'other')),
  ADD COLUMN system_id        UUID REFERENCES systems(id) ON DELETE SET NULL,
  ADD COLUMN appliance_id     UUID REFERENCES appliances(id) ON DELETE SET NULL,
  ADD COLUMN next_time_notes  TEXT;

ALTER TABLE project_phases
  ADD COLUMN planned_budget NUMERIC(12,2) CHECK (planned_budget >= 0);

ALTER TABLE project_budget_items
  ADD COLUMN purchased_on DATE NOT NULL DEFAULT CURRENT_DATE,
  ADD COLUMN quantity     NUMERIC(12,3) CHECK (quantity > 0),
  ADD COLUMN unit         TEXT,
  ADD COLUMN unit_price   NUMERIC(12,2) CHECK (unit_price >= 0),
  ADD COLUMN is_return    BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN is_fee       BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN item_key     TEXT;
UPDATE project_budget_items SET purchased_on = created_at::date;
CREATE INDEX idx_project_budget_items_item ON project_budget_items(project_id, item_key)
  WHERE deleted_at IS NULL;

ALTER TABLE project_contractors
  ADD COLUMN phase_id             UUID REFERENCES project_phases(id) ON DELETE SET NULL,
  ADD COLUMN site_days            TEXT,
  ADD COLUMN site_hours           TEXT,
  ADD COLUMN site_notes           TEXT,
  ADD COLUMN insurance_expires_on DATE,
  ADD COLUMN license_checked_on   DATE,
  ADD COLUMN found_via            TEXT;

ALTER TABLE project_photos
  ADD COLUMN taken_at TIMESTAMPTZ;
UPDATE project_photos SET taken_at = created_at;

ALTER TABLE project_journal_notes
  ADD COLUMN note_kind         TEXT NOT NULL DEFAULT 'note'
    CHECK (note_kind IN ('note', 'decided', 'follow_up')),
  ADD COLUMN is_pinned         BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN follow_up_done_at TIMESTAMPTZ,
  ADD COLUMN contact_id        UUID REFERENCES emergency_contacts(id) ON DELETE SET NULL,
  ADD COLUMN document_id       UUID REFERENCES documents(id) ON DELETE SET NULL;

ALTER TABLE project_photos
  ADD COLUMN note_id UUID REFERENCES project_journal_notes(id) ON DELETE SET NULL;

-- ── New tables ──────────────────────────────────────────────────────────────
CREATE TABLE project_budget_categories (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id     UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id        UUID NOT NULL REFERENCES auth.users(id),
  category       budget_category NOT NULL,
  planned_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (planned_amount >= 0),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (project_id, category)
);

CREATE TABLE project_trips (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id          UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id             UUID NOT NULL REFERENCES auth.users(id),
  vendor              TEXT NOT NULL,
  purchased_on        DATE NOT NULL DEFAULT CURRENT_DATE,
  receipt_document_id UUID REFERENCES documents(id) ON DELETE SET NULL,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE project_budget_items
  ADD COLUMN trip_id UUID REFERENCES project_trips(id) ON DELETE SET NULL;

CREATE TABLE project_contractor_payments (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id            UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  project_contractor_id UUID NOT NULL REFERENCES project_contractors(id) ON DELETE CASCADE,
  user_id               UUID NOT NULL REFERENCES auth.users(id),
  label                 TEXT NOT NULL,
  amount                NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
  due_on                DATE,
  paid_on               DATE,
  method                TEXT,
  receipt_document_id   UUID REFERENCES documents(id) ON DELETE SET NULL,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE project_photo_pairs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id         UUID NOT NULL REFERENCES auth.users(id),
  before_photo_id UUID NOT NULL REFERENCES project_photos(id) ON DELETE CASCADE,
  after_photo_id  UUID REFERENCES project_photos(id) ON DELETE SET NULL,
  name            TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE project_steps (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id    UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  phase_id      UUID REFERENCES project_phases(id) ON DELETE SET NULL,
  user_id       UUID NOT NULL REFERENCES auth.users(id),
  title         TEXT NOT NULL,
  kind          TEXT NOT NULL DEFAULT 'todo' CHECK (kind IN ('decision', 'todo')),
  due_date      DATE,
  done_at       TIMESTAMPTZ,
  contact_id    UUID REFERENCES emergency_contacts(id) ON DELETE SET NULL,
  snoozed_until DATE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_project_trips_project ON project_trips(project_id);
CREATE INDEX idx_project_payments_contractor ON project_contractor_payments(project_contractor_id);
CREATE INDEX idx_project_pairs_project ON project_photo_pairs(project_id);
CREATE INDEX idx_project_steps_project ON project_steps(project_id) WHERE done_at IS NULL;

-- updated_at triggers and RLS on the new tables (same project-ownership rule
-- as the existing children, with an explicit WITH CHECK).
DO $$
DECLARE t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'project_budget_categories', 'project_trips', 'project_contractor_payments',
    'project_photo_pairs', 'project_steps'
  ] LOOP
    EXECUTE format(
      'CREATE TRIGGER set_updated_at_%1$s BEFORE UPDATE ON %1$I
         FOR EACH ROW EXECUTE FUNCTION update_updated_at_column()', t);
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format(
      'CREATE POLICY "Users manage own %1$s" ON %1$I FOR ALL
         USING (EXISTS (SELECT 1 FROM projects p
                 JOIN properties prop ON prop.id = p.property_id
                 WHERE p.id = %1$I.project_id AND prop.user_id = auth.uid()
                   AND p.deleted_at IS NULL))
         WITH CHECK (user_id = auth.uid() AND EXISTS (SELECT 1 FROM projects p
                 JOIN properties prop ON prop.id = p.property_id
                 WHERE p.id = %1$I.project_id AND prop.user_id = auth.uid()
                   AND p.deleted_at IS NULL))', t);
  END LOOP;
END $$;

-- ── projects: the property must be the caller's ─────────────────────────────
DROP POLICY "Users manage own projects" ON projects;
CREATE POLICY "Users manage own projects" ON projects FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (SELECT 1 FROM properties pr
                WHERE pr.id = projects.property_id AND pr.user_id = auth.uid())
  );

-- ── Foreign-id ownership checks ─────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.check_project_refs()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public'
AS $$
DECLARE
  j          JSONB := to_jsonb(NEW);
  v_project  UUID  := (j->>'project_id')::uuid;
  v_property UUID;
  k          TEXT;
  ref        UUID;
BEGIN
  SELECT property_id INTO v_property FROM projects WHERE id = v_project;
  IF v_property IS NULL THEN
    RAISE EXCEPTION 'Project not found' USING ERRCODE = '42501';
  END IF;

  IF (j ? 'user_id') AND (j->>'user_id')::uuid IS DISTINCT FROM auth.uid() THEN
    RAISE EXCEPTION 'Row must be owned by the caller' USING ERRCODE = '42501';
  END IF;
  IF (j ? 'linked_by') AND (j->>'linked_by')::uuid IS DISTINCT FROM auth.uid() THEN
    RAISE EXCEPTION 'Row must be owned by the caller' USING ERRCODE = '42501';
  END IF;

  ref := NULLIF(j->>'phase_id', '')::uuid;
  IF ref IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_phases WHERE id = ref AND project_id = v_project
  ) THEN
    RAISE EXCEPTION 'Phase does not belong to this project' USING ERRCODE = '42501';
  END IF;

  FOREACH k IN ARRAY ARRAY['receipt_document_id', 'linked_document_id', 'document_id']
  LOOP
    ref := NULLIF(j->>k, '')::uuid;
    IF ref IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM documents d
      WHERE d.id = ref AND d.property_id = v_property AND d.deleted_at IS NULL
    ) THEN
      RAISE EXCEPTION 'Document does not belong to this home' USING ERRCODE = '42501';
    END IF;
  END LOOP;

  ref := NULLIF(j->>'contact_id', '')::uuid;
  IF ref IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM emergency_contacts c WHERE c.id = ref AND c.property_id = v_property
  ) THEN
    RAISE EXCEPTION 'Contact does not belong to this home' USING ERRCODE = '42501';
  END IF;

  FOREACH k IN ARRAY ARRAY['before_photo_id', 'after_photo_id']
  LOOP
    ref := NULLIF(j->>k, '')::uuid;
    IF ref IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM project_photos WHERE id = ref AND project_id = v_project
    ) THEN
      RAISE EXCEPTION 'Photo does not belong to this project' USING ERRCODE = '42501';
    END IF;
  END LOOP;

  ref := NULLIF(j->>'trip_id', '')::uuid;
  IF ref IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_trips WHERE id = ref AND project_id = v_project
  ) THEN
    RAISE EXCEPTION 'Trip does not belong to this project' USING ERRCODE = '42501';
  END IF;

  ref := NULLIF(j->>'note_id', '')::uuid;
  IF ref IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_journal_notes WHERE id = ref AND project_id = v_project
  ) THEN
    RAISE EXCEPTION 'Note does not belong to this project' USING ERRCODE = '42501';
  END IF;

  ref := NULLIF(j->>'project_contractor_id', '')::uuid;
  IF ref IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM project_contractors WHERE id = ref AND project_id = v_project
  ) THEN
    RAISE EXCEPTION 'Contractor does not belong to this project' USING ERRCODE = '42501';
  END IF;

  -- Photo files live under {user}/{property}/{project}/ in project-photos.
  IF TG_TABLE_NAME = 'project_photos' THEN
    FOREACH k IN ARRAY ARRAY['storage_path', 'thumbnail_path']
    LOOP
      IF j->>k IS NOT NULL AND j->>k NOT LIKE
         auth.uid()::text || '/' || v_property::text || '/' || v_project::text || '/%'
      THEN
        RAISE EXCEPTION 'File path is not in this project folder' USING ERRCODE = '42501';
      END IF;
    END LOOP;
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.check_project_refs() FROM PUBLIC, anon;

-- Updates re-check only when a checked column changes, so soft-deleting a row
-- whose linked document was removed later still works.
CREATE TRIGGER check_refs_project_phases BEFORE INSERT ON project_phases
  FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_budget_items
  BEFORE INSERT OR UPDATE OF user_id, project_id, phase_id, receipt_document_id, trip_id
  ON project_budget_items FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_contractors
  BEFORE INSERT OR UPDATE OF user_id, project_id, phase_id, contact_id, linked_document_id
  ON project_contractors FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_documents
  BEFORE INSERT OR UPDATE OF linked_by, project_id, document_id, contact_id
  ON project_documents FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_journal_notes
  BEFORE INSERT OR UPDATE OF user_id, project_id, phase_id, contact_id, document_id
  ON project_journal_notes FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_photos
  BEFORE INSERT OR UPDATE OF user_id, project_id, phase_id, note_id, storage_path, thumbnail_path
  ON project_photos FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_trips
  BEFORE INSERT OR UPDATE OF user_id, project_id, receipt_document_id
  ON project_trips FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_contractor_payments
  BEFORE INSERT OR UPDATE OF user_id, project_id, project_contractor_id, receipt_document_id
  ON project_contractor_payments FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_photo_pairs
  BEFORE INSERT OR UPDATE OF user_id, project_id, before_photo_id, after_photo_id
  ON project_photo_pairs FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_steps
  BEFORE INSERT OR UPDATE OF user_id, project_id, phase_id, contact_id
  ON project_steps FOR EACH ROW EXECUTE FUNCTION check_project_refs();
CREATE TRIGGER check_refs_project_budget_categories
  BEFORE INSERT OR UPDATE OF user_id, project_id
  ON project_budget_categories FOR EACH ROW EXECUTE FUNCTION check_project_refs();

-- ── move_budget: shift planned money between two categories atomically ──────
CREATE OR REPLACE FUNCTION public.move_budget(
  p_project_id UUID,
  p_from       budget_category,
  p_to         budget_category,
  p_amount     NUMERIC
) RETURNS void
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public'
AS $$
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE EXCEPTION 'Amount must be positive';
  END IF;
  IF p_from = p_to THEN
    RAISE EXCEPTION 'Pick two different categories';
  END IF;

  UPDATE project_budget_categories
  SET planned_amount = planned_amount - p_amount
  WHERE project_id = p_project_id AND category = p_from AND planned_amount >= p_amount;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Not enough planned in that category';
  END IF;

  INSERT INTO project_budget_categories (project_id, user_id, category, planned_amount)
  VALUES (p_project_id, auth.uid(), p_to, p_amount)
  ON CONFLICT (project_id, category)
  DO UPDATE SET planned_amount = project_budget_categories.planned_amount + p_amount;
END;
$$;

REVOKE ALL ON FUNCTION public.move_budget(UUID, budget_category, budget_category, NUMERIC)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.move_budget(UUID, budget_category, budget_category, NUMERIC)
  TO authenticated;

-- ── Rollback ────────────────────────────────────────────────────────────────
-- DROP FUNCTION move_budget(UUID, budget_category, budget_category, NUMERIC);
-- DROP TRIGGER check_refs_<table> ON <table>;  (each table above)
-- DROP FUNCTION check_project_refs();
-- DROP POLICY "Users manage own projects" ON projects; recreate with
--   USING/WITH CHECK (auth.uid() = user_id).
-- DROP TABLE project_steps, project_photo_pairs, project_contractor_payments,
--   project_budget_categories CASCADE; ALTER TABLE project_budget_items DROP
--   COLUMN trip_id; DROP TABLE project_trips;
-- DROP the added columns listed above. Enum values cannot be removed.
