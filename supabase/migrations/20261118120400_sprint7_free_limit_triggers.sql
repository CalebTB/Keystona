-- Sprint 7 (D8): server-side free-plan limits.
--
-- is_premium(uid): premium tier whose subscription_expires_at is null or in the
-- future, or a trial that has not ended. Internal helper: service_role only
-- (the triggers below are SECURITY DEFINER and call it as the owner), so a
-- client cannot probe another user's plan.
--
-- BEFORE INSERT triggers enforce, for the role `authenticated` only
-- (service_role, postgres and seed scripts bypass):
--   documents          25 live rows (deleted_at IS NULL; project receipts are
--                      documents rows, so they count, same as the client quota)
--   projects            2 live rows total, any status (deleting frees the slot)
--   emergency_contacts 10 rows
--
-- Error contract (the client maps it):
--   SQLSTATE KL001, message 'free_limit_reached:<resource>'
--   (<resource> = documents | projects | emergency_contacts),
--   DETAIL = the limit as a number. PostgREST returns code "KL001".
-- UPDATE paths are untouched, so users already over a limit keep their data.

CREATE OR REPLACE FUNCTION public.is_premium(p_uid uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT coalesce((
    SELECT (pf.subscription_tier IN ('premium', 'family')
            AND (pf.subscription_expires_at IS NULL OR pf.subscription_expires_at > now()))
        OR (pf.trial_ends_at IS NOT NULL AND pf.trial_ends_at > now())
      FROM public.profiles pf WHERE pf.id = p_uid
  ), false);
$$;
REVOKE ALL ON FUNCTION public.is_premium(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.is_premium(uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.enforce_free_limit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_limit int := TG_ARGV[0]::int;
  v_count int;
BEGIN
  IF auth.role() IS DISTINCT FROM 'authenticated' THEN
    RETURN NEW;
  END IF;
  IF public.is_premium(NEW.user_id) THEN
    RETURN NEW;
  END IF;

  IF TG_TABLE_NAME = 'documents' THEN
    SELECT count(*) INTO v_count FROM public.documents WHERE user_id = NEW.user_id AND deleted_at IS NULL;
  ELSIF TG_TABLE_NAME = 'projects' THEN
    SELECT count(*) INTO v_count FROM public.projects WHERE user_id = NEW.user_id AND deleted_at IS NULL;
  ELSIF TG_TABLE_NAME = 'emergency_contacts' THEN
    SELECT count(*) INTO v_count FROM public.emergency_contacts WHERE user_id = NEW.user_id;
  ELSE
    RETURN NEW;
  END IF;

  IF v_count >= v_limit THEN
    RAISE EXCEPTION 'free_limit_reached:%', TG_TABLE_NAME
      USING ERRCODE = 'KL001', DETAIL = v_limit::text;
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.enforce_free_limit() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.enforce_free_limit() TO service_role;

DROP TRIGGER IF EXISTS trg_free_limit_documents ON public.documents;
CREATE TRIGGER trg_free_limit_documents BEFORE INSERT ON public.documents
  FOR EACH ROW EXECUTE FUNCTION public.enforce_free_limit('25');
DROP TRIGGER IF EXISTS trg_free_limit_projects ON public.projects;
CREATE TRIGGER trg_free_limit_projects BEFORE INSERT ON public.projects
  FOR EACH ROW EXECUTE FUNCTION public.enforce_free_limit('2');
DROP TRIGGER IF EXISTS trg_free_limit_contacts ON public.emergency_contacts;
CREATE TRIGGER trg_free_limit_contacts BEFORE INSERT ON public.emergency_contacts
  FOR EACH ROW EXECUTE FUNCTION public.enforce_free_limit('10');

-- Rollback:
--   DROP TRIGGER trg_free_limit_documents ON public.documents;
--   DROP TRIGGER trg_free_limit_projects ON public.projects;
--   DROP TRIGGER trg_free_limit_contacts ON public.emergency_contacts;
--   DROP FUNCTION public.enforce_free_limit(); DROP FUNCTION public.is_premium(uuid);
