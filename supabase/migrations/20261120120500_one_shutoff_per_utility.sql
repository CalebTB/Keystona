-- ============================================================
-- Migration 20261120120500: one shutoff per utility per home
-- Saving a shutoff did select-then-insert, so a double tap could create two
-- rows for the same utility; every later .maybeSingle() read for it then
-- threw. The app now upserts on (property_id, utility_type).
-- ============================================================

-- Merge any duplicates first: keep the most recently updated row.
DELETE FROM public.utility_shutoffs a
USING public.utility_shutoffs b
WHERE a.property_id = b.property_id
  AND a.utility_type = b.utility_type
  AND (a.updated_at, a.id) < (b.updated_at, b.id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_utility_shutoffs_property_type
  ON public.utility_shutoffs (property_id, utility_type);

-- ============================================================
-- Rollback
-- DROP INDEX IF EXISTS public.uq_utility_shutoffs_property_type;
-- ============================================================
