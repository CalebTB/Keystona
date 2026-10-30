-- Lock the billing and account-state columns of profiles.
--
-- Until now `authenticated` held table-wide INSERT/UPDATE on profiles, and the
-- policy only checks `auth.uid() = id`, so a signed-in user could write their
-- own subscription_tier, trial_ends_at, subscription_id, account_status or
-- deletion_* columns straight through PostgREST. `anon` held the same grants
-- (RLS blocked it, but it should not have them).
--
-- Now: anon gets nothing; authenticated can write only the profile fields the
-- app edits. Billing and account state are written by service_role (webhooks,
-- Edge Functions, SECURITY DEFINER functions), which this does not touch.

REVOKE INSERT, UPDATE ON public.profiles FROM PUBLIC, anon, authenticated;

GRANT INSERT (id, display_name, email, avatar_url, timezone, climate_zone)
  ON public.profiles TO authenticated;

GRANT UPDATE (
  display_name, email, avatar_url, timezone, climate_zone,
  onboarding_completed, onboarding_step,
  last_app_open, setup_guide_hidden_at, reminders_reviewed_at
) ON public.profiles TO authenticated;

-- Rollback:
--   GRANT INSERT, UPDATE ON public.profiles TO authenticated;
--   GRANT INSERT, UPDATE ON public.profiles TO anon;
