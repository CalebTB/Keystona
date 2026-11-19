-- Sprint 7: get_account_summary(), request_account_deletion(), cancel_account_deletion().

-- One round trip for the Hub / Plan / Export / Delete screens. SECURITY INVOKER:
-- RLS applies and every query also filters on auth.uid() explicitly.
CREATE OR REPLACE FUNCTION public.get_account_summary()
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT jsonb_build_object(
    'documents_count',   (SELECT count(*) FROM public.documents d
                           WHERE d.user_id = auth.uid() AND d.deleted_at IS NULL),
    'documents_bytes',   (SELECT coalesce(sum(d.file_size_bytes), 0)::bigint FROM public.documents d
                           WHERE d.user_id = auth.uid() AND d.deleted_at IS NULL),
    'projects_count',    (SELECT count(*) FROM public.projects p
                           WHERE p.user_id = auth.uid() AND p.deleted_at IS NULL),
    'projects_actual_spent', (SELECT coalesce(sum(p.actual_spent), 0) FROM public.projects p
                           WHERE p.user_id = auth.uid() AND p.deleted_at IS NULL),
    'emergency_contacts_count', (SELECT count(*) FROM public.emergency_contacts c
                           WHERE c.user_id = auth.uid()),
    'pinned_contacts_count', (SELECT count(*) FROM public.emergency_contacts c
                           WHERE c.user_id = auth.uid() AND c.is_favorite),
    'reminders_off_count', (SELECT count(*) FROM public.maintenance_tasks t
                           WHERE t.user_id = auth.uid() AND t.deleted_at IS NULL
                             AND t.notifications_enabled = false),
    'task_completions_count', (SELECT count(*) FROM public.task_completions tc
                           WHERE tc.user_id = auth.uid()),
    'systems_count',     (SELECT count(*) FROM public.systems s
                           WHERE s.user_id = auth.uid() AND s.deleted_at IS NULL),
    'appliances_count',  (SELECT count(*) FROM public.appliances a
                           WHERE a.user_id = auth.uid() AND a.deleted_at IS NULL),
    'year_built',        (SELECT pr.year_built FROM public.properties pr
                           WHERE pr.user_id = auth.uid() AND pr.deleted_at IS NULL
                           ORDER BY pr.created_at LIMIT 1),
    'subscription_tier', (SELECT pf.subscription_tier::text FROM public.profiles pf WHERE pf.id = auth.uid()),
    'subscription_period', (SELECT pf.subscription_period FROM public.profiles pf WHERE pf.id = auth.uid()),
    'subscription_expires_at', (SELECT pf.subscription_expires_at FROM public.profiles pf WHERE pf.id = auth.uid()),
    'trial_ends_at',     (SELECT pf.trial_ends_at FROM public.profiles pf WHERE pf.id = auth.uid()),
    'account_status',    (SELECT pf.account_status::text FROM public.profiles pf WHERE pf.id = auth.uid()),
    'deletion_scheduled_at', (SELECT pf.deletion_scheduled_at FROM public.profiles pf WHERE pf.id = auth.uid())
  );
$$;
REVOKE ALL ON FUNCTION public.get_account_summary() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_account_summary() TO authenticated, service_role;

-- Starts the 30-day deletion window. Idempotent: a second call while pending
-- keeps the original schedule. Returns the purge date.
CREATE OR REPLACE FUNCTION public.request_account_deletion()
RETURNS timestamptz
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_scheduled timestamptz;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;

  UPDATE public.profiles
     SET account_status = 'pending_deletion',
         deletion_requested_at = CASE WHEN account_status = 'pending_deletion'
                                      THEN deletion_requested_at ELSE now() END,
         deletion_scheduled_at = CASE WHEN account_status = 'pending_deletion'
                                      THEN deletion_scheduled_at ELSE now() + interval '30 days' END
   WHERE id = v_uid
   RETURNING deletion_scheduled_at INTO v_scheduled;

  IF v_scheduled IS NULL THEN
    RAISE EXCEPTION 'profile_not_found' USING ERRCODE = 'P0002';
  END IF;
  RETURN v_scheduled;
END;
$$;
REVOKE ALL ON FUNCTION public.request_account_deletion() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_account_deletion() TO authenticated, service_role;

-- Reverses a pending deletion for auth.uid(). Returns true when it restored
-- something, false when the account was not pending.
CREATE OR REPLACE FUNCTION public.cancel_account_deletion()
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_rows int;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  UPDATE public.profiles
     SET account_status = 'active',
         deletion_requested_at = NULL,
         deletion_scheduled_at = NULL
   WHERE id = v_uid AND account_status = 'pending_deletion';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  RETURN v_rows > 0;
END;
$$;
REVOKE ALL ON FUNCTION public.cancel_account_deletion() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_account_deletion() TO authenticated, service_role;

-- Rollback:
--   DROP FUNCTION IF EXISTS public.get_account_summary();
--   DROP FUNCTION IF EXISTS public.request_account_deletion();
--   DROP FUNCTION IF EXISTS public.cancel_account_deletion();
