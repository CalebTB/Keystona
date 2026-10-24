-- Follow-up to 20261024120000: owner/path checks apply to signed-in callers only
-- (auth.uid() IS NOT NULL), so service-role writes are not rejected.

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
  v_caller   UUID  := auth.uid();
  k          TEXT;
  ref        UUID;
BEGIN
  SELECT property_id INTO v_property FROM projects WHERE id = v_project;
  IF v_property IS NULL THEN
    RAISE EXCEPTION 'Project not found' USING ERRCODE = '42501';
  END IF;

  -- Backend writes (service role, no signed-in user) are trusted for owner and
  -- path; the reference checks below still apply to everyone.
  IF v_caller IS NOT NULL THEN
    IF (j ? 'user_id') AND (j->>'user_id')::uuid IS DISTINCT FROM v_caller THEN
      RAISE EXCEPTION 'Row must be owned by the caller' USING ERRCODE = '42501';
    END IF;
    IF (j ? 'linked_by') AND (j->>'linked_by')::uuid IS DISTINCT FROM v_caller THEN
      RAISE EXCEPTION 'Row must be owned by the caller' USING ERRCODE = '42501';
    END IF;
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
  IF TG_TABLE_NAME = 'project_photos' AND v_caller IS NOT NULL THEN
    FOREACH k IN ARRAY ARRAY['storage_path', 'thumbnail_path']
    LOOP
      IF j->>k IS NOT NULL AND j->>k NOT LIKE
         v_caller::text || '/' || v_property::text || '/' || v_project::text || '/%'
      THEN
        RAISE EXCEPTION 'File path is not in this project folder' USING ERRCODE = '42501';
      END IF;
    END LOOP;
  END IF;

  RETURN NEW;
END;
$$;

