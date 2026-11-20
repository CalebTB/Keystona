-- ============================================================
-- Migration 20261120120400: delete a document category in one step
-- The app moved the category's documents, then deleted the category. RLS
-- hides soft-deleted documents, so those were never moved and the delete
-- then failed on documents.category_id (23503) after the live ones had
-- already moved. This function moves every document (deleted ones too) and
-- deletes the category in one transaction. Returns the ids of the LIVE
-- documents it moved, which the app keeps for Undo.
-- Errors: P0002 category not found / not the caller's / a system category;
--         22023 bad target category.
-- ============================================================

CREATE OR REPLACE FUNCTION public.delete_document_category(p_category_id uuid, p_move_to uuid)
RETURNS uuid[]
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO ''
AS $function$
DECLARE
  v_uid uuid := auth.uid();
  v_moved uuid[];
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '42501';
  END IF;
  PERFORM 1 FROM public.document_categories
   WHERE id = p_category_id AND user_id = v_uid AND coalesce(is_system, false) = false
   FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'category_not_found' USING ERRCODE = 'P0002';
  END IF;
  IF p_move_to = p_category_id OR NOT EXISTS (
    SELECT 1 FROM public.document_categories
     WHERE id = p_move_to AND (coalesce(is_system, false) OR user_id = v_uid)
  ) THEN
    RAISE EXCEPTION 'invalid_target' USING ERRCODE = '22023';
  END IF;

  SELECT coalesce(array_agg(id), '{}') INTO v_moved
    FROM public.documents
   WHERE category_id = p_category_id AND user_id = v_uid AND deleted_at IS NULL;

  UPDATE public.documents SET category_id = p_move_to
   WHERE category_id = p_category_id AND user_id = v_uid;

  DELETE FROM public.document_categories WHERE id = p_category_id;
  RETURN v_moved;
END;
$function$;

REVOKE ALL ON FUNCTION public.delete_document_category(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_document_category(uuid, uuid) TO authenticated, service_role;

-- ============================================================
-- Rollback
-- DROP FUNCTION IF EXISTS public.delete_document_category(uuid, uuid);
-- ============================================================
