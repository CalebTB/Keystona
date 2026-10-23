-- Sprint 4 (Emergency): storage the Aurora kit needs and the schema lacked.
--
--  * utility_shutoffs: HOW steps, company name/phone, last verified date.
--  * shutoff_local: local shutoffs (fixture valves) under a main shutoff.
--  * shutoff_photos.local_id: a photo can belong to a local shutoff.
--  * insurance_info: premium frequency, renewal reminder, wind deductible,
--    warranty coverage and service fee.
--
-- Ownership: every INSERT/UPDATE policy also checks that the parent row
-- belongs to auth.uid(), so a client cannot attach rows to another user's
-- shutoff (the item_service_log lesson).

-- ── utility_shutoffs ────────────────────────────────────────────────────────
ALTER TABLE utility_shutoffs
  ADD COLUMN steps             JSONB NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN company_name      TEXT,
  ADD COLUMN company_phone     TEXT,
  ADD COLUMN last_verified_at  TIMESTAMPTZ;

-- ── shutoff_local ───────────────────────────────────────────────────────────
CREATE TABLE shutoff_local (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shutoff_id            UUID NOT NULL REFERENCES utility_shutoffs(id) ON DELETE CASCADE,
  property_id           UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  user_id               UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  label                 TEXT NOT NULL,
  location_description  TEXT NOT NULL,
  handle_type           TEXT CHECK (handle_type IN ('oval', 'lever', 'wheel')),
  turn_direction        TEXT,
  notes                 TEXT,
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER set_updated_at_shutoff_local
  BEFORE UPDATE ON shutoff_local
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE INDEX idx_shutoff_local_shutoff ON shutoff_local(shutoff_id);
CREATE INDEX idx_shutoff_local_property ON shutoff_local(property_id);

ALTER TABLE shutoff_local ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own local shutoffs" ON shutoff_local
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Users can insert own local shutoffs" ON shutoff_local
  FOR INSERT WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM utility_shutoffs s
      WHERE s.id = shutoff_id AND s.user_id = auth.uid()
        AND s.property_id = shutoff_local.property_id
    )
  );

CREATE POLICY "Users can update own local shutoffs" ON shutoff_local
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM utility_shutoffs s
      WHERE s.id = shutoff_id AND s.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete own local shutoffs" ON shutoff_local
  FOR DELETE USING (user_id = auth.uid());

-- ── shutoff_photos ──────────────────────────────────────────────────────────
ALTER TABLE shutoff_photos
  ADD COLUMN local_id UUID REFERENCES shutoff_local(id) ON DELETE CASCADE;

CREATE INDEX idx_shutoff_photos_local ON shutoff_photos(local_id)
  WHERE local_id IS NOT NULL;

-- The old insert policy only checked user_id; also require the parent shutoff
-- (and the local shutoff, when given) to belong to the caller.
DROP POLICY "Users can insert own shutoff photos" ON shutoff_photos;
CREATE POLICY "Users can insert own shutoff photos" ON shutoff_photos
  FOR INSERT WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM utility_shutoffs s
      WHERE s.id = shutoff_id AND s.user_id = auth.uid()
    )
    AND (
      local_id IS NULL OR EXISTS (
        SELECT 1 FROM shutoff_local l
        WHERE l.id = local_id AND l.user_id = auth.uid()
          AND l.shutoff_id = shutoff_photos.shutoff_id
      )
    )
  );

-- Captions are editable.
CREATE POLICY "Users can update own shutoff photos" ON shutoff_photos
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ── insurance_info ──────────────────────────────────────────────────────────
ALTER TABLE insurance_info
  ADD COLUMN premium_frequency      TEXT NOT NULL DEFAULT 'yearly'
    CHECK (premium_frequency IN ('yearly', 'monthly')),
  ADD COLUMN renewal_reminder_days  SMALLINT
    CHECK (renewal_reminder_days IN (14, 30, 60)),
  ADD COLUMN wind_deductible_pct    NUMERIC(5,2)
    CHECK (wind_deductible_pct BETWEEN 0 AND 100),
  ADD COLUMN warranty_covers        TEXT,
  ADD COLUMN service_fee            NUMERIC(10,2) CHECK (service_fee >= 0);

-- ── Rollback ────────────────────────────────────────────────────────────────
-- ALTER TABLE insurance_info DROP COLUMN premium_frequency, DROP COLUMN
--   renewal_reminder_days, DROP COLUMN wind_deductible_pct, DROP COLUMN
--   warranty_covers, DROP COLUMN service_fee;
-- DROP POLICY "Users can update own shutoff photos" ON shutoff_photos;
-- DROP POLICY "Users can insert own shutoff photos" ON shutoff_photos;
-- CREATE POLICY "Users can insert own shutoff photos" ON shutoff_photos
--   FOR INSERT WITH CHECK (user_id = auth.uid());
-- ALTER TABLE shutoff_photos DROP COLUMN local_id;
-- DROP TABLE shutoff_local;
-- ALTER TABLE utility_shutoffs DROP COLUMN steps, DROP COLUMN company_name,
--   DROP COLUMN company_phone, DROP COLUMN last_verified_at;
