-- Sprint 6 (D1): three-pillar Home score, mirrors HomeTrack_Health_Score_Algorithm.md.
--   composite = 0.5 maintenance + 0.3 documents + 0.2 emergency
-- Baseline document categories are matched by system document_types name:
--   insurance : 'Homeowners Policy'
--   mortgage/deed : 'Deed', 'Mortgage Statement'
--   property tax  : 'Property Tax Assessment', 'Tax Return (Property)'
-- Pillars are computed "as of" a date so the 30-day trend uses the same logic
-- (rows created after the as-of date are ignored; task status and deletes use
-- current values, an accepted approximation: no history table).

CREATE OR REPLACE FUNCTION public._home_score_pillars(p_property_id uuid, p_as_of date)
RETURNS TABLE (maint numeric, docs numeric, emerg numeric)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_on_time  INT; v_late INT; v_overdue INT; v_total INT;
  v_maint    NUMERIC;
  v_base     INT;  v_docs_total INT; v_bonus NUMERIC; v_pen NUMERIC;
  v_doc      NUMERIC;
  v_shut     INT;  v_contacts INT; v_contact_score NUMERIC; v_ins NUMERIC;
BEGIN
  -- Maintenance (turned-off reminders excluded from numerator and denominator)
  SELECT COUNT(DISTINCT t.id) FILTER (WHERE c.completed_date <= t.due_date),
         COUNT(DISTINCT t.id) FILTER (WHERE c.completed_date >  t.due_date)
    INTO v_on_time, v_late
  FROM maintenance_tasks t
  JOIN task_completions c ON c.task_id = t.id AND c.completed_date <= p_as_of
  WHERE t.property_id = p_property_id
    AND t.deleted_at IS NULL
    AND t.notifications_enabled IS NOT FALSE
    AND t.status = 'completed'
    AND t.due_date >= (p_as_of - INTERVAL '12 months');

  SELECT COUNT(*) INTO v_overdue
  FROM maintenance_tasks t
  WHERE t.property_id = p_property_id
    AND t.deleted_at IS NULL
    AND t.notifications_enabled IS NOT FALSE
    AND t.due_date >= (p_as_of - INTERVAL '12 months')
    AND t.due_date < p_as_of
    AND t.status <> 'skipped'
    AND (t.status <> 'completed' OR p_as_of < CURRENT_DATE)
    AND NOT EXISTS (SELECT 1 FROM task_completions c
                    WHERE c.task_id = t.id AND c.completed_date <= p_as_of);

  v_total := v_on_time + v_late + v_overdue;
  IF v_total = 0 THEN
    v_maint := 100;
  ELSE
    v_maint := GREATEST(0, (v_on_time + v_late * 0.5) / v_total * 100 - v_overdue * 5);
  END IF;

  -- Documents
  WITH d AS (
    SELECT dt.name AS type_name, doc.expiration_date
    FROM documents doc
    LEFT JOIN document_types dt ON dt.id = doc.document_type_id
    WHERE doc.property_id = p_property_id
      AND doc.deleted_at IS NULL
      AND doc.created_at < (p_as_of + 1)
  )
  SELECT (EXISTS (SELECT 1 FROM d WHERE type_name = 'Homeowners Policy')::int
        + EXISTS (SELECT 1 FROM d WHERE type_name IN ('Deed', 'Mortgage Statement'))::int
        + EXISTS (SELECT 1 FROM d WHERE type_name IN ('Property Tax Assessment', 'Tax Return (Property)'))::int),
         (SELECT COUNT(*) FROM d),
         CASE WHEN (SELECT MAX(expiration_date) FROM d WHERE type_name = 'Homeowners Policy')
                   < p_as_of - 30 THEN 15 ELSE 0 END
    INTO v_base, v_docs_total, v_pen;

  v_bonus := LEAST(20, GREATEST(0, v_docs_total - v_base) * 4);
  v_doc   := GREATEST(0, v_base / 3.0 * 80 + v_bonus - v_pen);

  -- Emergency: shutoffs 60% (location AND photo), contacts 25%, insurance 15%
  SELECT COUNT(DISTINCT s.utility_type) INTO v_shut
  FROM utility_shutoffs s
  WHERE s.property_id = p_property_id
    AND s.created_at < (p_as_of + 1)
    AND length(btrim(coalesce(s.location_description, ''))) > 0
    AND EXISTS (SELECT 1 FROM shutoff_photos p
                WHERE p.shutoff_id = s.id AND p.created_at < (p_as_of + 1));

  SELECT COUNT(*) INTO v_contacts
  FROM emergency_contacts ec
  WHERE ec.property_id = p_property_id AND ec.created_at < (p_as_of + 1);
  v_contact_score := CASE WHEN v_contacts >= 3 THEN 100 WHEN v_contacts = 2 THEN 75
                          WHEN v_contacts = 1 THEN 50 ELSE 0 END;

  SELECT CASE WHEN EXISTS (
           SELECT 1 FROM insurance_info i
           WHERE i.property_id = p_property_id AND i.deleted_at IS NULL
             AND i.created_at < (p_as_of + 1)
             AND length(btrim(coalesce(i.policy_number, ''))) > 0
             AND length(btrim(coalesce(i.carrier, ''))) > 0
             AND length(btrim(coalesce(i.claims_phone, ''))) > 0
         ) THEN 100 ELSE 0 END INTO v_ins;

  RETURN QUERY SELECT v_maint, v_doc,
    (LEAST(v_shut, 3) / 3.0 * 100) * 0.60 + v_contact_score * 0.25 + v_ins * 0.15;
END;
$$;

-- Internal helper: callable only by the definer wrapper below.
REVOKE EXECUTE ON FUNCTION public._home_score_pillars(uuid, date) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_home_score_breakdown(p_property_id uuid)
RETURNS json
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_created  TIMESTAMPTZ;
  v_age      INT;
  v_withheld BOOLEAN;
  n          RECORD;
  p          RECORD;
  v_comp     NUMERIC;
  v_delta    INT;
BEGIN
  -- Ownership only: a null auth.uid() (service role / anon) matches nothing.
  SELECT created_at INTO v_created
  FROM properties
  WHERE id = p_property_id AND user_id = auth.uid() AND deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Property not found or access denied';
  END IF;

  -- Day 1 = creation day (UTC date).
  v_age      := (CURRENT_DATE - (v_created AT TIME ZONE 'UTC')::date) + 1;
  v_withheld := v_age < 30;

  SELECT * INTO n FROM public._home_score_pillars(p_property_id, CURRENT_DATE);
  v_comp := n.maint * 0.5 + n.docs * 0.3 + n.emerg * 0.2;

  IF NOT v_withheld THEN
    SELECT * INTO p FROM public._home_score_pillars(p_property_id, CURRENT_DATE - 30);
    v_delta := ROUND(v_comp)::int - ROUND(p.maint * 0.5 + p.docs * 0.3 + p.emerg * 0.2)::int;
  END IF;

  RETURN json_build_object(
    'maint',             ROUND(n.maint)::int,
    'docs',              ROUND(n.docs)::int,
    'emerg',             ROUND(n.emerg)::int,
    'composite',         ROUND(v_comp)::int,
    'trend_delta',       v_delta,
    'property_age_days', v_age,
    'withheld',          v_withheld
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_home_score_breakdown(uuid) FROM PUBLIC, anon;
GRANT  EXECUTE ON FUNCTION public.get_home_score_breakdown(uuid) TO authenticated;

-- ROLLBACK:
-- DROP FUNCTION IF EXISTS public.get_home_score_breakdown(uuid);
-- DROP FUNCTION IF EXISTS public._home_score_pillars(uuid, date);
