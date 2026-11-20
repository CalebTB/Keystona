-- Sprint 9 (Home History Report) 2/3: server-side snapshot builders.
--
-- The server decides what is in a report; the client only chooses options.
-- build_home_report / build_project_page are SECURITY INVOKER (RLS applies, and they
-- additionally check auth.uid() owns the property so they stay safe when the
-- SECURITY DEFINER publish RPCs call them). Structured data only, never sentences.
--
-- Always excluded (D8): owner name/email, contact phones/emails, every free-text note
-- (task/completion/findings/document/contractor review), OCR text, Ownership /
-- Insurance / Financial documents, down payment, contract amounts, payment schedule.
-- Next-time notes only on a one-project page when the owner switches them on.
-- Serial numbers and policy numbers are masked (last 4); on a link (publish) always.
-- Emergency info is built only for a PDF file, never for a link.
--
-- Snapshot top-level keys (home): version, kind, generated_on, config, property,
--   glance, systems, improvements, log, belongings, documents, emergency
--   (a section that is off is null).
-- Snapshot top-level keys (project): version, kind, generated_on, config, property
--   (city/state only), project.

-- ------------------------------------------------------------------ config helpers

CREATE OR REPLACE FUNCTION public._report_bool_map(p_in jsonb, p_allowed text[], p_defaults jsonb)
RETURNS jsonb
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $$
DECLARE
  k text;
  v_in jsonb := coalesce(p_in, '{}'::jsonb);
  v_out jsonb := p_defaults;
BEGIN
  IF jsonb_typeof(v_in) <> 'object' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;
  FOR k IN SELECT jsonb_object_keys(v_in) LOOP
    IF NOT (k = ANY (p_allowed)) OR jsonb_typeof(v_in -> k) <> 'boolean' THEN
      RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
    END IF;
    v_out := jsonb_set(v_out, ARRAY[k], v_in -> k);
  END LOOP;
  RETURN v_out;
END;
$$;

-- Validates a home report config (whitelist, types, enum values) and fills defaults.
CREATE OR REPLACE FUNCTION public._report_config_home(p_config jsonb)
RETURNS jsonb
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $$
DECLARE
  c jsonb := coalesce(p_config, '{}'::jsonb);
  k text;
  v_purpose text;
  v_money text;
  v_attach text;
  v_ids jsonb := '[]'::jsonb;
  v_el text;
  v_inprog jsonb;
BEGIN
  IF jsonb_typeof(c) <> 'object' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;
  FOR k IN SELECT jsonb_object_keys(c) LOOP
    IF k NOT IN ('purpose', 'sections', 'money', 'privacy', 'attachments', 'project_ids', 'include_in_progress') THEN
      RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
    END IF;
  END LOOP;

  v_purpose := coalesce(c ->> 'purpose', 'sell');
  IF c ? 'purpose' AND jsonb_typeof(c -> 'purpose') <> 'string' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;
  IF v_purpose NOT IN ('sell', 'insurance', 'refi', 'me') THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;

  v_money := coalesce(c ->> 'money', 'totals');
  IF c ? 'money' AND jsonb_typeof(c -> 'money') <> 'string' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;
  IF v_money NOT IN ('every', 'totals', 'none') THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;

  v_attach := coalesce(c ->> 'attachments', 'list');
  IF c ? 'attachments' AND jsonb_typeof(c -> 'attachments') <> 'string' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;
  IF v_attach NOT IN ('list', 'append', 'zip') THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;

  IF c ? 'project_ids' THEN
    IF jsonb_typeof(c -> 'project_ids') <> 'array' OR jsonb_array_length(c -> 'project_ids') > 50 THEN
      RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
    END IF;
    FOR v_el IN SELECT jsonb_array_elements(c -> 'project_ids')::text LOOP
      v_el := trim(both '"' from v_el);
      IF v_el !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
        RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
      END IF;
      IF NOT (v_ids ? lower(v_el)) THEN
        v_ids := v_ids || to_jsonb(lower(v_el));
      END IF;
    END LOOP;
  END IF;

  v_inprog := coalesce(c -> 'include_in_progress', 'false'::jsonb);
  IF jsonb_typeof(v_inprog) <> 'boolean' THEN
    RAISE EXCEPTION 'invalid_config' USING ERRCODE = '22023';
  END IF;

  RETURN jsonb_build_object(
    'purpose', v_purpose,
    'sections', public._report_bool_map(
      c -> 'sections',
      ARRAY['glance', 'systems', 'improvements', 'log', 'belongings', 'emergency'],
      '{"glance":true,"systems":true,"improvements":true,"log":false,"belongings":false,"emergency":false}'::jsonb),
    'money', v_money,
    'privacy', public._report_bool_map(
      c -> 'privacy',
      ARRAY['hide_price', 'owner_label', 'mask_serials', 'hide_interior_photos'],
      '{"hide_price":true,"owner_label":false,"mask_serials":true,"hide_interior_photos":false}'::jsonb),
    'attachments', v_attach,
    'project_ids', v_ids,
    'include_in_progress', v_inprog
  );
END;
$$;

-- One-project page config: show_cost / show_contractors / show_next_time.
CREATE OR REPLACE FUNCTION public._report_config_project(p_config jsonb)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT public._report_bool_map(
    p_config,
    ARRAY['show_cost', 'show_contractors', 'show_next_time'],
    '{"show_cost":false,"show_contractors":true,"show_next_time":false}'::jsonb);
$$;

-- Hash of a snapshot; generated_on is excluded so a republish on a new day with no
-- data change keeps the hash (the app's "stays up to date" check compares hashes).
CREATE OR REPLACE FUNCTION public.report_snapshot_hash(p_snapshot jsonb)
RETURNS text
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT encode(extensions.digest(convert_to((p_snapshot - 'generated_on')::text, 'UTF8'), 'sha256'), 'hex');
$$;

-- ------------------------------------------------------------------ item readings

-- Systems + appliances with the same lifespan reading as the Dart LifespanReading:
-- life = override ?? round((min+max)/2) ?? min ?? max; age in years from months
-- (+ days/30.4375); systems without an install date fall back to Jan 1 of year_built
-- (estimated); bands plenty <75, aging <90, end_of_life <=100, past >100.
CREATE OR REPLACE FUNCTION public._report_items(p_property_id uuid, p_year_built int, p_today date)
RETURNS TABLE (
  kind text, id uuid, name text, brand text, model text, category text, location text,
  start_date date, start_year int, estimated boolean, life_years int, age_years numeric,
  life_used_pct numeric, band text, replace_year int, replacement_cost numeric,
  serial text, warranty_expiration date, purchase_price numeric, purchase_year int
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
  WITH base AS (
    SELECT 'system'::text AS k, s.id, s.name, s.brand, s.model, s.category::text AS cat, s.location AS loc,
           s.installation_date AS sd, true AS fb,
           s.expected_lifespan_min AS mn, s.expected_lifespan_max AS mx, s.lifespan_override AS ov,
           s.estimated_replacement_cost AS rc, s.serial_number AS sn, s.warranty_expiration AS we,
           s.purchase_price AS pp
      FROM systems s
     WHERE s.property_id = p_property_id AND s.deleted_at IS NULL
       AND s.status::text IN ('active', 'needs_repair')
    UNION ALL
    SELECT 'appliance', a.id, a.name, a.brand, a.model, a.category::text, a.location,
           a.purchase_date, false,
           a.expected_lifespan_min, a.expected_lifespan_max, a.lifespan_override,
           a.estimated_replacement_cost, a.serial_number, a.warranty_expiration, a.purchase_price
      FROM appliances a
     WHERE a.property_id = p_property_id AND a.deleted_at IS NULL
       AND a.status::text IN ('active', 'needs_repair')
  ), life AS (
    SELECT b.*,
           CASE WHEN l.lf > 0 THEN l.lf END AS lf,
           CASE WHEN b.sd IS NOT NULL THEN b.sd
                WHEN b.fb AND p_year_built BETWEEN 1 AND extract(year FROM p_today)::int
                  THEN make_date(p_year_built, 1, 1) END AS st,
           (b.sd IS NULL) AS est
      FROM base b
      CROSS JOIN LATERAL (
        SELECT coalesce(b.ov::int,
                        CASE WHEN b.mn IS NOT NULL AND b.mx IS NOT NULL THEN round((b.mn + b.mx) / 2.0)::int END,
                        b.mn::int, b.mx::int) AS lf
      ) l
  ), aged AS (
    SELECT l.*,
           CASE WHEN l.st IS NOT NULL THEN
             greatest(0, ((extract(year FROM p_today) - extract(year FROM l.st)) * 12
                        + (extract(month FROM p_today) - extract(month FROM l.st))
                        + (extract(day FROM p_today) - extract(day FROM l.st)) / 30.4375) / 12.0)
           END AS age
      FROM life l
  )
  SELECT g.k, g.id, g.name, g.brand, g.model, g.cat, g.loc,
         g.st,
         extract(year FROM g.st)::int,
         (g.st IS NOT NULL AND g.est),
         g.lf,
         round(g.age, 2),
         CASE WHEN g.age IS NOT NULL AND g.lf IS NOT NULL THEN round(g.age * 100 / g.lf, 1) END,
         CASE WHEN g.age IS NULL OR g.lf IS NULL THEN NULL
              WHEN g.age * 100 / g.lf < 75 THEN 'plenty'
              WHEN g.age * 100 / g.lf < 90 THEN 'aging'
              WHEN g.age * 100 / g.lf <= 100 THEN 'end_of_life'
              ELSE 'past' END,
         CASE WHEN g.st IS NOT NULL AND g.lf IS NOT NULL THEN extract(year FROM g.st)::int + g.lf END,
         g.rc, g.sn, g.we, g.pp,
         extract(year FROM g.sd)::int
    FROM aged g;
$$;

-- ------------------------------------------------------------------ project entry

-- Paid lines (budget items with an actual cost that are not returns, plus paid
-- contractor payments) and how many carry a receipt; permit / warranty tags.
CREATE OR REPLACE FUNCTION public._report_project_docs(p_project_id uuid)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
  WITH lines AS (
    SELECT bi.receipt_document_id AS rid FROM project_budget_items bi
     WHERE bi.project_id = p_project_id AND bi.deleted_at IS NULL
       AND coalesce(bi.is_return, false) = false AND coalesce(bi.actual_cost, 0) > 0
    UNION ALL
    SELECT cp.receipt_document_id FROM project_contractor_payments cp
     WHERE cp.project_id = p_project_id AND cp.paid_on IS NOT NULL
  ), agg AS (
    SELECT count(*)::int AS paid, count(rid)::int AS documented FROM lines
  ), pd AS (
    SELECT count(*)::int AS n,
           coalesce(bool_or(link_type::text = 'permit'), false) AS permit,
           coalesce(bool_or(link_type::text = 'warranty'), false) AS warranty
      FROM project_documents WHERE project_id = p_project_id
  )
  SELECT jsonb_build_object(
    'paid_lines', agg.paid,
    'documented_lines', agg.documented,
    'has_permit', pd.permit,
    'has_warranty', pd.warranty,
    'owner_reported', (pd.n = 0 AND agg.documented = 0)
  ) FROM agg, pd;
$$;

CREATE OR REPLACE FUNCTION public._report_project_entry(
  p_project_id uuid, p_property_id uuid,
  p_show_cost boolean, p_show_contractors boolean, p_owner_label boolean, p_show_next boolean)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
  SELECT jsonb_build_object(
      'id', p.id,
      'name', p.name,
      'work_type', p.work_type,
      'status', p.status::text,
      'started_on', p.actual_start_date,
      'finished_on', p.actual_end_date,
      'duration_days', CASE WHEN p.actual_start_date IS NOT NULL AND p.actual_end_date IS NOT NULL
                            THEN p.actual_end_date - p.actual_start_date END,
      'cost', CASE WHEN p_show_cost THEN p.actual_spent END,
      'photo_count', (SELECT count(*)::int FROM project_photos ph
                       WHERE ph.project_id = p.id AND ph.photo_type::text IN ('before', 'after', 'progress')),
      'pair', (SELECT jsonb_build_object('before_path', b.storage_path, 'after_path', a.storage_path)
                 FROM project_photo_pairs pp
                 JOIN project_photos b ON b.id = pp.before_photo_id
                 JOIN project_photos a ON a.id = pp.after_photo_id
                WHERE pp.project_id = p.id
                ORDER BY pp.created_at LIMIT 1),
      'contractors', CASE WHEN p_show_contractors THEN
        (SELECT coalesce(jsonb_agg(DISTINCT nm), '[]'::jsonb) FROM (
           SELECT coalesce(nullif(btrim(ec.company_name), ''),
                           CASE WHEN NOT p_owner_label THEN nullif(btrim(ec.name), '') END) AS nm
             FROM project_contractors pc
             JOIN emergency_contacts ec ON ec.id = pc.contact_id
            WHERE pc.project_id = p.id) x
          WHERE nm IS NOT NULL) END,
      'phase_total', (SELECT count(*)::int FROM project_phases ph WHERE ph.project_id = p.id AND ph.deleted_at IS NULL),
      'phase_done', (SELECT count(*)::int FROM project_phases ph
                      WHERE ph.project_id = p.id AND ph.deleted_at IS NULL AND ph.status::text = 'completed'),
      'docs', public._report_project_docs(p.id)
    ) || CASE WHEN p_show_next THEN jsonb_build_object('next_time_notes', p.next_time_notes) ELSE '{}'::jsonb END
  FROM projects p
  WHERE p.id = p_project_id AND p.property_id = p_property_id AND p.deleted_at IS NULL;
$$;

-- ------------------------------------------------------------------ home builder

CREATE OR REPLACE FUNCTION public._build_home_report(p_property_id uuid, p_config jsonb, p_public boolean)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_uid uuid := auth.uid();
  cfg jsonb := public._report_config_home(p_config);
  sec jsonb := cfg -> 'sections';
  prv jsonb := cfg -> 'privacy';
  v_money text := cfg ->> 'money';
  v_attach text := cfg ->> 'attachments';
  v_each boolean := (cfg ->> 'money') = 'every';
  v_costs boolean := (cfg ->> 'money') <> 'none';
  v_owner boolean := (prv ->> 'owner_label')::boolean;
  v_mask boolean := p_public OR (prv ->> 'mask_serials')::boolean;
  v_price boolean := NOT p_public AND (cfg ->> 'purpose') = 'me' AND NOT (prv ->> 'hide_price')::boolean;
  v_today date := current_date;
  v_year int := extract(year FROM current_date)::int;
  v_ids uuid[] := ARRAY(SELECT jsonb_array_elements_text(cfg -> 'project_ids')::uuid);
  v_inprog boolean := (cfg ->> 'include_in_progress')::boolean;
  p public.properties%ROWTYPE;
  v_ot int; v_tt int; v_overdue int;
  v_e_total int; v_e_doc int;
  v_sugg jsonb;
  v_glance jsonb; v_property jsonb; v_systems jsonb; v_improv jsonb;
  v_log jsonb; v_belong jsonb; v_docs jsonb; v_emerg jsonb;
  v_proj_ids uuid[];
  v_warr int; v_proj_doc int; v_spent numeric; v_proj_count int;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  SELECT * INTO p FROM properties pr
   WHERE pr.id = p_property_id AND pr.user_id = v_uid AND pr.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  IF p_public AND (sec ->> 'emergency')::boolean THEN
    RAISE EXCEPTION 'emergency_not_linkable' USING ERRCODE = 'KL303';
  END IF;

  -- Projects that go in: finished ones the owner picked, plus in-progress ones on request.
  SELECT coalesce(array_agg(pj.id ORDER BY pj.actual_end_date DESC NULLS LAST, pj.created_at DESC), '{}')
    INTO v_proj_ids
    FROM projects pj
   WHERE pj.property_id = p_property_id AND pj.deleted_at IS NULL
     AND ((pj.status::text = 'completed' AND pj.id = ANY (v_ids))
          OR (v_inprog AND pj.status::text IN ('in_progress', 'on_hold')));

  -- Header facts. Purchase price only for "Just for me" with the switch off, never on a link;
  -- down payment never.
  v_property := jsonb_build_object(
    'street', p.address_line1, 'city', p.city, 'state', p.state, 'zip', p.zip_code,
    'property_type', p.property_type, 'year_built', p.year_built, 'square_feet', p.square_feet,
    'bedrooms', p.bedrooms, 'bathrooms', p.bathrooms, 'climate_zone', p.climate_zone);
  IF v_price THEN
    v_property := v_property || jsonb_build_object('purchase_price', p.purchase_price, 'purchase_date', p.purchase_date);
  END IF;

  -- Maintenance on time (mirrors _home_score_pillars; all time).
  WITH comp AS (
    SELECT t.id, bool_or(c.completed_date <= t.due_date) AS ot
      FROM maintenance_tasks t
      JOIN task_completions c ON c.task_id = t.id
     WHERE t.property_id = p_property_id AND t.deleted_at IS NULL
       AND t.notifications_enabled IS NOT FALSE AND t.status::text = 'completed'
     GROUP BY t.id)
  SELECT count(*) FILTER (WHERE ot)::int, count(*)::int INTO v_ot, v_tt FROM comp;
  SELECT count(*)::int INTO v_overdue
    FROM maintenance_tasks t
   WHERE t.property_id = p_property_id AND t.deleted_at IS NULL
     AND t.notifications_enabled IS NOT FALSE
     AND t.due_date < v_today AND t.status::text NOT IN ('skipped', 'completed')
     AND NOT EXISTS (SELECT 1 FROM task_completions c WHERE c.task_id = t.id);
  v_tt := v_tt + v_overdue;

  -- Record: entries (completions + service log + included finished projects) and how many
  -- have a document, receipt or photo behind them.
  WITH entries AS (
    SELECT 'task'::text AS k, c.id, t.name AS title, c.completed_date AS d,
           coalesce(c.service_cost, 0) + coalesce(c.materials_cost, 0) AS cost,
           (coalesce(cardinality(c.linked_document_ids), 0) > 0
            OR EXISTS (SELECT 1 FROM completion_photos cp WHERE cp.completion_id = c.id)) AS documented
      FROM task_completions c
      JOIN maintenance_tasks t ON t.id = c.task_id
     WHERE c.property_id = p_property_id AND t.deleted_at IS NULL
    UNION ALL
    SELECT 'service', l.id, l.title, l.service_date, coalesce(l.cost, 0), (l.document_id IS NOT NULL)
      FROM item_service_log l WHERE l.property_id = p_property_id
    UNION ALL
    SELECT 'project', pj.id, pj.name, pj.actual_end_date, coalesce(pj.actual_spent, 0),
           ((public._report_project_docs(pj.id) ->> 'documented_lines')::int > 0
            OR EXISTS (SELECT 1 FROM project_documents pd WHERE pd.project_id = pj.id))
      FROM projects pj WHERE pj.id = ANY (v_proj_ids) AND pj.status::text = 'completed'
  ), top AS (
    SELECT * FROM entries WHERE NOT documented ORDER BY cost DESC, d DESC NULLS LAST LIMIT 1
  )
  SELECT (SELECT count(*)::int FROM entries), (SELECT count(*)::int FROM entries WHERE documented),
         (SELECT jsonb_build_object('kind', k, 'title', title, 'date', d) FROM top)
    INTO v_e_total, v_e_doc, v_sugg;
  IF v_sugg IS NULL THEN
    SELECT jsonb_build_object('kind', 'system', 'title', s.name, 'date', s.installation_date)
      INTO v_sugg
      FROM systems s
     WHERE s.property_id = p_property_id AND s.deleted_at IS NULL AND s.status::text IN ('active', 'needs_repair')
       AND NOT EXISTS (SELECT 1 FROM documents d WHERE d.linked_system_id = s.id AND d.deleted_at IS NULL)
     ORDER BY s.installation_date NULLS LAST LIMIT 1;
  END IF;
  IF v_sugg IS NOT NULL AND v_e_total > 0 THEN
    v_sugg := v_sugg || jsonb_build_object('percent_after', least(100, round((v_e_doc + 1) * 100.0 / (v_e_total + CASE WHEN v_sugg ->> 'kind' = 'system' THEN 1 ELSE 0 END))::int));
  END IF;

  SELECT count(*)::int, coalesce(sum(pj.actual_spent), 0)
    INTO v_proj_count, v_spent
    FROM projects pj WHERE pj.id = ANY (v_proj_ids) AND pj.status::text = 'completed';

  SELECT count(*)::int INTO v_warr
    FROM public._report_items(p_property_id, p.year_built, v_today) i
   WHERE i.warranty_expiration >= v_today;

  v_glance := jsonb_build_object(
    'record_percent', CASE WHEN v_e_total > 0 THEN round(v_e_doc * 100.0 / v_e_total)::int ELSE 0 END,
    'entries_total', v_e_total,
    'entries_documented', v_e_doc,
    'tasks_total', v_tt,
    'tasks_on_time', v_ot,
    'improvements_count', v_proj_count,
    'improvements_spent', CASE WHEN v_costs THEN v_spent END,
    'warranties_active', v_warr,
    'suggestion', v_sugg,
    'worth_knowing', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
               'name', i.name, 'kind', i.kind, 'installed_year', i.start_year, 'band', i.band,
               'life_used_pct', i.life_used_pct,
               'replacement_cost', CASE WHEN v_costs THEN i.replacement_cost END)
             ORDER BY i.life_used_pct DESC)
        FROM (SELECT * FROM public._report_items(p_property_id, p.year_built, v_today) x
               WHERE x.band IN ('end_of_life', 'past') ORDER BY x.life_used_pct DESC LIMIT 3) i
    ), '[]'::jsonb));

  -- Systems & upkeep.
  IF (sec ->> 'systems')::boolean THEN
    v_systems := jsonb_build_object(
      'rows', coalesce((
        SELECT jsonb_agg(jsonb_build_object(
                 'name', i.name, 'brand', i.brand, 'category', i.category,
                 'installed_year', i.start_year, 'installed_on', CASE WHEN NOT i.estimated THEN i.start_date END,
                 'estimated', i.estimated, 'life_years', i.life_years,
                 'life_used_pct', i.life_used_pct, 'band', i.band,
                 'upkeep_count', up.n, 'upkeep_last', up.last_on, 'upkeep_season', up.season,
                 'warranty_to', CASE WHEN i.warranty_expiration >= v_today THEN i.warranty_expiration END,
                 'serial',
                   CASE WHEN i.serial IS NULL OR btrim(i.serial) = '' THEN NULL
                        WHEN v_mask THEN repeat(chr(8226), 4) || right(btrim(i.serial), 4)
                        ELSE btrim(i.serial) END)
               ORDER BY i.start_year NULLS LAST, i.name)
          FROM public._report_items(p_property_id, p.year_built, v_today) i
          CROSS JOIN LATERAL (
            WITH ev AS (
              SELECT c.completed_date AS d
                FROM task_completions c
                JOIN maintenance_tasks t ON t.id = c.task_id
               WHERE t.linked_system_id = i.id AND t.deleted_at IS NULL AND c.property_id = p_property_id
              UNION ALL
              SELECT l.service_date FROM item_service_log l
               WHERE l.system_id = i.id AND l.property_id = p_property_id
            )
            SELECT (SELECT count(*)::int FROM ev) AS n,
                   (SELECT max(d) FROM ev) AS last_on,
                   (SELECT s.season FROM (
                       SELECT CASE WHEN extract(month FROM d) IN (12, 1, 2) THEN 'winter'
                                   WHEN extract(month FROM d) IN (3, 4, 5) THEN 'spring'
                                   WHEN extract(month FROM d) IN (6, 7, 8) THEN 'summer'
                                   ELSE 'fall' END AS season, count(*) AS n2
                         FROM ev GROUP BY 1 ORDER BY 2 DESC, 1 LIMIT 1) s) AS season
          ) up
         WHERE i.kind = 'system'), '[]'::jsonb),
      'appliances', (
        SELECT jsonb_build_object(
                 'count', count(*)::int,
                 'avg_age_years', round(avg(i.age_years), 1),
                 'warranties_active', count(*) FILTER (WHERE i.warranty_expiration >= v_today)::int)
          FROM public._report_items(p_property_id, p.year_built, v_today) i WHERE i.kind = 'appliance'),
      'coming_up', coalesce((
        SELECT jsonb_agg(jsonb_build_object('year', u.yr, 'kind', u.k, 'name', u.nm,
                                            'cost', CASE WHEN v_costs THEN u.cost END)
                         ORDER BY u.yr, u.nm)
          FROM (
            SELECT greatest(i.replace_year, v_year + 1) AS yr, 'replace'::text AS k, i.name AS nm,
                   i.replacement_cost AS cost
              FROM public._report_items(p_property_id, p.year_built, v_today) i
             WHERE i.replace_year IS NOT NULL AND greatest(i.replace_year, v_year + 1) < v_year + 6
            UNION ALL
            SELECT extract(year FROM t.due_date)::int, 'task', t.name, t.estimated_cost
              FROM maintenance_tasks t
             WHERE t.property_id = p_property_id AND t.deleted_at IS NULL
               AND t.recurrence_interval_years IS NOT NULL AND t.estimated_cost IS NOT NULL
               AND t.status::text NOT IN ('completed', 'skipped')
               AND extract(year FROM t.due_date) BETWEEN v_year + 1 AND v_year + 5
          ) u), '[]'::jsonb));
  END IF;

  -- Improvements: only the projects the owner picked.
  IF (sec ->> 'improvements')::boolean THEN
    v_improv := jsonb_build_object('items', coalesce((
      SELECT jsonb_agg(public._report_project_entry(pid, p_property_id, v_costs, true, v_owner, false) ORDER BY ord)
        FROM unnest(v_proj_ids) WITH ORDINALITY AS u(pid, ord)), '[]'::jsonb));
  END IF;

  -- Full maintenance log: completions + service log, one line each. No notes, findings,
  -- completed_by, contractor person names or phones.
  IF (sec ->> 'log')::boolean THEN
    v_log := jsonb_build_object('entries', coalesce((
      SELECT jsonb_agg(jsonb_build_object('kind', e.k, 'date', e.d, 'title', e.title, 'provider', e.provider,
                                          'cost', CASE WHEN v_each THEN e.cost END,
                                          'documented', e.documented)
                       ORDER BY e.d DESC)
        FROM (
          SELECT * FROM (
            SELECT 'task'::text AS k, c.completed_date AS d, t.name AS title,
                   nullif(btrim(c.contractor_company), '') AS provider,
                   nullif(coalesce(c.service_cost, 0) + coalesce(c.materials_cost, 0), 0) AS cost,
                   (coalesce(cardinality(c.linked_document_ids), 0) > 0
                    OR EXISTS (SELECT 1 FROM completion_photos cp WHERE cp.completion_id = c.id)) AS documented
              FROM task_completions c JOIN maintenance_tasks t ON t.id = c.task_id
             WHERE c.property_id = p_property_id AND t.deleted_at IS NULL
            UNION ALL
            SELECT 'service', l.service_date, l.title, nullif(btrim(l.provider), ''), l.cost,
                   (l.document_id IS NOT NULL)
              FROM item_service_log l WHERE l.property_id = p_property_id
          ) all_e ORDER BY d DESC LIMIT 500
        ) e), '[]'::jsonb));
  END IF;

  -- Belongings: appliances by room; photos dropped by "leave out photos of the inside".
  IF (sec ->> 'belongings')::boolean THEN
    v_belong := jsonb_build_object('rooms', coalesce((
      SELECT jsonb_agg(jsonb_build_object('room', r.room, 'items', r.items) ORDER BY r.room)
        FROM (
          SELECT coalesce(nullif(btrim(i.location), ''), 'Other') AS room,
                 jsonb_agg(jsonb_build_object(
                   'name', i.name, 'brand', i.brand, 'model', i.model, 'purchase_year', i.purchase_year,
                   'value', CASE WHEN v_each THEN i.purchase_price END,
                   'serial', CASE WHEN i.serial IS NULL OR btrim(i.serial) = '' THEN NULL
                                  WHEN v_mask THEN repeat(chr(8226), 4) || right(btrim(i.serial), 4)
                                  ELSE btrim(i.serial) END,
                   'photos', CASE WHEN (prv ->> 'hide_interior_photos')::boolean THEN '[]'::jsonb ELSE
                     coalesce((SELECT jsonb_agg(ph.file_path) FROM (
                        SELECT ip.file_path FROM item_photos ip WHERE ip.appliance_id = i.id
                         ORDER BY ip.created_at LIMIT 3) ph), '[]'::jsonb) END)
                 ORDER BY i.name) AS items
            FROM public._report_items(p_property_id, p.year_built, v_today) i
           WHERE i.kind = 'appliance'
           GROUP BY 1) r), '[]'::jsonb));
  END IF;

  -- Documents: eligible categories only. Titles and dates; file paths only when the
  -- originals travel with the PDF (append / zip). Never Ownership, Insurance, Financial.
  v_docs := jsonb_build_object('mode', v_attach, 'items', coalesce((
    SELECT jsonb_agg(jsonb_build_object(
             'id', d.id, 'title', d.name, 'type', dt.name, 'category', dc.name,
             'date', d.created_at::date, 'pages', d.page_count, 'mime_type', d.mime_type)
             || CASE WHEN v_attach IN ('append', 'zip') THEN jsonb_build_object('file_path', d.file_path) ELSE '{}'::jsonb END
             ORDER BY d.created_at DESC)
      FROM (SELECT x.* FROM documents x
              JOIN document_categories xc ON xc.id = x.category_id
             WHERE x.property_id = p_property_id AND x.deleted_at IS NULL
               AND xc.name IN ('Warranties & Manuals', 'Maintenance Records', 'Permits & Compliance')
             ORDER BY x.created_at DESC LIMIT 200) d
      JOIN document_categories dc ON dc.id = d.category_id
      LEFT JOIN document_types dt ON dt.id = d.document_type_id), '[]'::jsonb));

  -- Emergency (PDF file only): shutoff locations, contact companies, insurer with masked
  -- policy number. No phones, emails or free-text instructions.
  IF (sec ->> 'emergency')::boolean THEN
    v_emerg := jsonb_build_object(
      'shutoffs', coalesce((
        SELECT jsonb_agg(jsonb_build_object('utility', s.utility_type, 'location', s.location_description,
                                            'valve_type', s.valve_type) ORDER BY s.utility_type)
          FROM utility_shutoffs s WHERE s.property_id = p_property_id), '[]'::jsonb),
      'contacts', coalesce((
        SELECT jsonb_agg(jsonb_build_object(
                 'category', ec.category::text, 'company', nullif(btrim(ec.company_name), ''),
                 'name', CASE WHEN v_owner THEN NULL ELSE nullif(btrim(ec.name), '') END)
                 ORDER BY ec.category::text)
          FROM emergency_contacts ec WHERE ec.property_id = p_property_id), '[]'::jsonb),
      'insurance', (
        SELECT jsonb_build_object(
                 'carrier', i.carrier, 'policy_type', i.policy_type,
                 'policy', CASE WHEN i.policy_number IS NULL OR btrim(i.policy_number) = '' THEN NULL
                                ELSE repeat(chr(8226), 4) || right(btrim(i.policy_number), 4) END)
          FROM insurance_info i
         WHERE i.property_id = p_property_id AND i.deleted_at IS NULL
         ORDER BY i.created_at DESC LIMIT 1));
  END IF;

  RETURN jsonb_build_object(
    'version', 1, 'kind', 'home', 'generated_on', v_today, 'config', cfg,
    'property', v_property, 'glance', v_glance, 'systems', v_systems, 'improvements', v_improv,
    'log', v_log, 'belongings', v_belong, 'documents', v_docs, 'emergency', v_emerg);
END;
$$;

CREATE OR REPLACE FUNCTION public.build_home_report(p_property_id uuid, p_config jsonb)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$ SELECT public._build_home_report(p_property_id, p_config, false); $$;

-- ------------------------------------------------------------------ project builder

CREATE OR REPLACE FUNCTION public._build_project_page(p_project_id uuid, p_config jsonb)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_uid uuid := auth.uid();
  cfg jsonb := public._report_config_project(p_config);
  pj public.projects%ROWTYPE;
  pr public.properties%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  SELECT * INTO pj FROM projects x WHERE x.id = p_project_id AND x.user_id = v_uid AND x.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  SELECT * INTO pr FROM properties y WHERE y.id = pj.property_id AND y.user_id = v_uid AND y.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  RETURN jsonb_build_object(
    'version', 1, 'kind', 'project', 'generated_on', current_date, 'config', cfg,
    'property', jsonb_build_object('city', pr.city, 'state', pr.state),
    'project', public._report_project_entry(
      pj.id, pj.property_id, (cfg ->> 'show_cost')::boolean, (cfg ->> 'show_contractors')::boolean,
      false, (cfg ->> 'show_next_time')::boolean));
END;
$$;

CREATE OR REPLACE FUNCTION public.build_project_page(p_project_id uuid, p_config jsonb)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$ SELECT public._build_project_page(p_project_id, p_config); $$;

-- ------------------------------------------------------------------ grants

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    '_report_bool_map(jsonb, text[], jsonb)', '_report_config_home(jsonb)', '_report_config_project(jsonb)',
    '_report_items(uuid, int, date)', '_report_project_docs(uuid)',
    '_report_project_entry(uuid, uuid, boolean, boolean, boolean, boolean)',
    '_build_home_report(uuid, jsonb, boolean)', '_build_project_page(uuid, jsonb)',
    'build_home_report(uuid, jsonb)', 'build_project_page(uuid, jsonb)', 'report_snapshot_hash(jsonb)']
  LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO authenticated, service_role', f);
  END LOOP;
END $$;
-- Note: the underscore helpers stay executable by authenticated on purpose: the SECURITY INVOKER
-- builders call them as the caller. They are RLS-bound and own-property-checked.

-- Rollback:
--   DROP FUNCTION IF EXISTS public.build_project_page(uuid, jsonb), public._build_project_page(uuid, jsonb),
--     public.build_home_report(uuid, jsonb), public._build_home_report(uuid, jsonb, boolean),
--     public._report_project_entry(uuid, uuid, boolean, boolean, boolean, boolean),
--     public._report_project_docs(uuid), public._report_items(uuid, int, date),
--     public.report_snapshot_hash(jsonb), public._report_config_project(jsonb),
--     public._report_config_home(jsonb), public._report_bool_map(jsonb, text[], jsonb);
