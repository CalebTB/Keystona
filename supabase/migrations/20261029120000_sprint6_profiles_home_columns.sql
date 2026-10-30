-- Sprint 6 (Home tab), D4: three additive per-user timestamps on profiles.
--   last_app_open          returning-user state (30+ days away)
--   setup_guide_hidden_at  "Hide the setup guide"
--   reminders_reviewed_at  setup step "Review your reminders"
-- No policy or grant change: the existing "Users can update own profile"
-- policy (auth.uid() = id) already limits UPDATE to the owner's row, and
-- table-level UPDATE grants cover the new columns.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS last_app_open          TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS setup_guide_hidden_at  TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS reminders_reviewed_at  TIMESTAMPTZ;

-- ROLLBACK:
-- ALTER TABLE public.profiles
--   DROP COLUMN IF EXISTS reminders_reviewed_at,
--   DROP COLUMN IF EXISTS setup_guide_hidden_at,
--   DROP COLUMN IF EXISTS last_app_open;
