-- ============================================================
-- Migration 20261120120300: deleting a system or appliance hides its reminders
-- The delete copy promises "its reminders come off your list", but
-- soft_delete_system/appliance only marked the item, so linked tasks kept
-- counting toward Home Health and notifying. The tasks now get the same
-- deleted_at stamp as the item; restore brings back exactly those tasks
-- (same stamp), not ones the user deleted separately.
-- ============================================================

CREATE OR REPLACE FUNCTION public.soft_delete_system(p_system_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $function$
DECLARE v_now timestamptz := now();
BEGIN
  UPDATE systems SET deleted_at = v_now
  WHERE id = p_system_id AND user_id = auth.uid() AND deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'System not found or access denied';
  END IF;
  UPDATE maintenance_tasks SET deleted_at = v_now
  WHERE linked_system_id = p_system_id AND user_id = auth.uid() AND deleted_at IS NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.restore_system(p_system_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $function$
DECLARE v_at timestamptz;
BEGIN
  SELECT deleted_at INTO v_at FROM systems
  WHERE id = p_system_id AND user_id = auth.uid() AND deleted_at IS NOT NULL
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'System not found or access denied';
  END IF;
  UPDATE systems SET deleted_at = NULL WHERE id = p_system_id;
  UPDATE maintenance_tasks SET deleted_at = NULL
  WHERE linked_system_id = p_system_id AND user_id = auth.uid() AND deleted_at = v_at;
END;
$function$;

CREATE OR REPLACE FUNCTION public.soft_delete_appliance(p_appliance_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $function$
DECLARE v_now timestamptz := now();
BEGIN
  UPDATE appliances SET deleted_at = v_now
  WHERE id = p_appliance_id AND user_id = auth.uid() AND deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Appliance not found or access denied';
  END IF;
  UPDATE maintenance_tasks SET deleted_at = v_now
  WHERE linked_appliance_id = p_appliance_id AND user_id = auth.uid() AND deleted_at IS NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.restore_appliance(p_appliance_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $function$
DECLARE v_at timestamptz;
BEGIN
  SELECT deleted_at INTO v_at FROM appliances
  WHERE id = p_appliance_id AND user_id = auth.uid() AND deleted_at IS NOT NULL
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Appliance not found or access denied';
  END IF;
  UPDATE appliances SET deleted_at = NULL WHERE id = p_appliance_id;
  UPDATE maintenance_tasks SET deleted_at = NULL
  WHERE linked_appliance_id = p_appliance_id AND user_id = auth.uid() AND deleted_at = v_at;
END;
$function$;

-- Grants are unchanged by CREATE OR REPLACE (authenticated, service_role).

-- ============================================================
-- Rollback: the previous bodies only updated the item row, e.g.
-- CREATE OR REPLACE FUNCTION public.soft_delete_system(p_system_id uuid) RETURNS void
-- LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $f$
-- BEGIN
--   UPDATE systems SET deleted_at = NOW()
--   WHERE id = p_system_id AND user_id = auth.uid() AND deleted_at IS NULL;
--   IF NOT FOUND THEN RAISE EXCEPTION 'System not found or access denied'; END IF;
-- END; $f$;
-- (same shape for restore_system, soft_delete_appliance, restore_appliance)
-- ============================================================
