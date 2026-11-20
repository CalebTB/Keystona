-- Sprint 9 (Home History Report) backend test. Safe anywhere: BEGIN ... ROLLBACK.
-- Needs migrations 20261119120000..20261119120200 and the profiles
-- dev@keystona.app, TestUser@gmail.com and test@gmail.com (free).
-- Via the Supabase MCP only the LAST statement's result comes back, so a failure
-- raises an exception carrying the message and success ends with `select 'PASS'`.
begin;

-- Run a scalar select as a role/user; returns the value as jsonb.
create function pg_temp.q(p_uid uuid, p_role text, p_sql text) returns jsonb
language plpgsql as $$
declare r jsonb;
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_uid, 'role', p_role)::text, true);
  execute format('set local role %I', p_role);
  execute 'select to_jsonb(v) from (' || p_sql || ') x(v)' into r;
  reset role;
  return r;
end $$;

-- The statement must fail with exactly this SQLSTATE.
create function pg_temp.expect(p_uid uuid, p_role text, p_sql text, p_state text, p_label text)
returns void language plpgsql as $$
declare ok boolean := false; got text := 'none';
begin
  begin
    perform pg_temp.q(p_uid, p_role, p_sql);
  exception when others then
    got := sqlstate;
    ok := (sqlstate = p_state);
  end;
  reset role;
  if not ok then raise exception 'FAIL: % (expected %, got %)', p_label, p_state, got; end if;
end $$;

-- Same, for a write statement (INSERT/UPDATE/DELETE), run as-is: q() wraps its
-- SQL in a subquery, where data-modifying statements are not allowed (0A000).
create function pg_temp.expect_write(p_uid uuid, p_role text, p_sql text, p_state text, p_label text)
returns void language plpgsql as $$
declare ok boolean := false; got text := 'none';
begin
  begin
    perform set_config('request.jwt.claims',
      json_build_object('sub', p_uid, 'role', p_role)::text, true);
    execute format('set local role %I', p_role);
    execute p_sql;
  exception when others then
    got := sqlstate;
    ok := (sqlstate = p_state);
  end;
  reset role;
  if not ok then raise exception 'FAIL: % (expected %, got %)', p_label, p_state, got; end if;
end $$;

do $$
declare
  a uuid; b uuid; f uuid;
  prop uuid; pj uuid; pj2 uuid; ec uuid; ph1 uuid; ph2 uuid; sysid uuid; tid uuid;
  cat_own uuid; cat_war uuid;
  cfg jsonb; s jsonb; t text; pub jsonb; pub2 jsonb; rid uuid; tok text; tok_old text;
  r jsonb; n int; h text; pjl jsonb; code text;
  sn constant text := 'SECRETNOTE';
  base text;
  forbidden text[] := array[
    'SECRETNOTE', 'PERSONNAME', '555-0100', '555-0199', 'SECRETOCR', 'OWNERDOC', 'DELETEDDOC',
    'DELETEDSYS', 'SN123456789', 'APPSERIAL9999', 'SECRETNEXT', 'UNPICKED', 'POLICY123456',
    '412345', '98765', 'dev@keystona.app'];
  w text;
begin
  select id into a from profiles where email = 'dev@keystona.app';
  select id into b from profiles where email = 'TestUser@gmail.com';
  select id into f from profiles where email = 'test@gmail.com';
  if a is null or b is null or f is null then raise exception 'SKIP: needs the three test profiles'; end if;
  -- A and B premium for this test (rolled back); F stays free.
  update profiles set subscription_tier = 'premium', subscription_expires_at = null where id in (a, b);
  update profiles set subscription_tier = 'free', subscription_expires_at = null, trial_ends_at = null where id = f;
  select id into cat_own from document_categories where name = 'Ownership Documents';
  select id into cat_war from document_categories where name = 'Warranties & Manuals';

  -- ============================================================ fixtures (as postgres)
  -- One live property per user (idx_properties_one_per_user): set A's real
  -- property aside so the fixture can take its place. Rolled back.
  update properties set deleted_at = now() where user_id = a and deleted_at is null;
  insert into properties (user_id, address_line1, city, state, zip_code, year_built, purchase_price, down_payment)
    values (a, '1428 Elm Hollow Ln', 'Springfield', 'AL', '35758', 1998, 412345.67, 98765.43)
    returning id into prop;
  insert into systems (property_id, user_id, category, system_type, name, brand, serial_number, notes,
                       installation_date, expected_lifespan_min, expected_lifespan_max, warranty_expiration,
                       estimated_replacement_cost)
    values (prop, a, (enum_range(null::system_category))[1], 'furnace', 'Furnace', 'Northline', 'SN123456789',
            sn || '-sys', date '2014-06-01', 12, 12, current_date + 400, 1600)
    returning id into sysid;
  insert into systems (property_id, user_id, category, system_type, name, deleted_at)
    values (prop, a, (enum_range(null::system_category))[1], 'x', 'DELETEDSYS', now());
  insert into appliances (property_id, user_id, category, appliance_type, name, serial_number, location, notes)
    values (prop, a, (enum_range(null::appliance_category))[1], 'washer', 'Washer', 'APPSERIAL9999', 'Laundry', sn || '-app');
  insert into maintenance_tasks (property_id, user_id, name, category, due_date, status, linked_system_id)
    values (prop, a, 'Fall furnace service', 'hvac', current_date - 30, 'completed', sysid) returning id into tid;
  insert into task_completions (task_id, user_id, property_id, completed_date, contractor_name, contractor_company,
                                contractor_phone, service_cost, notes)
    values (tid, a, prop, current_date - 31, 'PERSONNAME', 'Acme HVAC', '555-0100', 100, sn || '-comp');
  insert into documents (property_id, user_id, name, category_id, file_path, ocr_text, notes)
    values (prop, a, 'Deed copy OWNERDOC', cat_own, a::text || '/d1.pdf', 'SECRETOCR', sn || '-doc'),
           (prop, a, 'Furnace warranty', cat_war, a::text || '/d2.pdf', 'SECRETOCR', sn || '-doc');
  insert into documents (property_id, user_id, name, category_id, file_path, deleted_at)
    values (prop, a, 'DELETEDDOC', cat_war, a::text || '/d3.pdf', now());
  insert into emergency_contacts (property_id, user_id, name, category, phone_primary, company_name)
    values (prop, a, 'PERSONNAME2', (enum_range(null::contact_category))[1], '555-0199', 'Bob Plumbing')
    returning id into ec;
  insert into insurance_info (property_id, user_id, policy_type, carrier, policy_number)
    values (prop, a, 'homeowners', 'Acme Mutual', 'POLICY123456');
  insert into utility_shutoffs (property_id, user_id, utility_type, location_description)
    values (prop, a, 'water', 'Basement, north wall');
  insert into projects (property_id, user_id, name, status, actual_start_date, actual_end_date, actual_spent, next_time_notes)
    values (prop, a, 'Guest bath refresh', 'completed', current_date - 60, current_date - 30, 2240, 'SECRETNEXT')
    returning id into pj;
  insert into projects (property_id, user_id, name, status, actual_spent)
    values (prop, a, 'UNPICKED', 'completed', 310) returning id into pj2;
  insert into project_photos (project_id, user_id, storage_path, photo_type)
    values (pj, a, 'u/p/before.jpg', 'before') returning id into ph1;
  insert into project_photos (project_id, user_id, storage_path, photo_type)
    values (pj, a, 'u/p/after.jpg', 'after') returning id into ph2;
  insert into project_photo_pairs (project_id, user_id, before_photo_id, after_photo_id)
    values (pj, a, ph1, ph2);
  insert into project_contractors (project_id, contact_id, user_id, contract_amount)
    values (pj, ec, a, 99999);
  insert into project_budget_items (project_id, user_id, name, actual_cost, is_paid)
    values (pj, a, 'Tile', 100, true);

  base := format('%L::jsonb', jsonb_build_object(
    'purpose', 'sell', 'money', 'totals',
    'sections', jsonb_build_object('systems', true, 'improvements', true, 'log', true, 'belongings', true),
    'privacy', jsonb_build_object('owner_label', true),
    'attachments', 'list', 'project_ids', jsonb_build_array(pj)));

  -- ============================================================ 1. anon gets nothing
  perform pg_temp.expect(null, 'anon', 'select count(*) from public.home_reports', '42501', 'anon reads home_reports');
  perform pg_temp.expect(null, 'anon', format('select public.build_home_report(%L, %s)', prop, base), '42501', 'anon build_home_report');
  perform pg_temp.expect(null, 'anon', format('select public.publish_home_report(%L, %s)', prop, base), '42501', 'anon publish');
  perform pg_temp.expect(null, 'anon', format('select public.revoke_home_report(%L)', prop), '42501', 'anon revoke');
  perform pg_temp.expect(null, 'anon', 'select public.report_for_link(''x'')', '42501', 'anon report_for_link');
  perform pg_temp.expect(null, 'anon', 'select public.report_for_code(''x'')', '42501', 'anon report_for_code');
  perform pg_temp.expect(null, 'anon', 'select public.report_rate_hit(''x'', 1)', '42501', 'anon rate hit');
  perform pg_temp.expect(null, 'anon', 'select count(*) from public.report_rate_limits', '42501', 'anon rate table');
  -- authenticated: lookups are service_role only, tables are not writable
  perform pg_temp.expect(a, 'authenticated', 'select public.report_for_link(''x'')', '42501', 'authed report_for_link');
  perform pg_temp.expect(a, 'authenticated', 'select public.record_report_view(gen_random_uuid())::text', '42501', 'authed record view');
  perform pg_temp.expect(a, 'authenticated', 'select count(*) from public.report_rate_limits', '42501', 'authed rate table');
  perform pg_temp.expect_write(a, 'authenticated',
    format('insert into public.home_reports (user_id, property_id, kind, code, link_token, snapshot, snapshot_hash) values (%L, %L, ''home'', ''AAAAA'', ''0123456789012345678901'', ''{}'', ''h'')', a, prop),
    '42501', 'authed direct insert into home_reports');

  -- ============================================================ 2. Premium required
  perform pg_temp.expect(f, 'authenticated', format('select public.publish_home_report(%L, %s)', prop, base), 'KL301', 'free publish');
  perform pg_temp.expect(f, 'authenticated', format('select public.publish_project_link(%L, ''{}'')', pj), 'KL301', 'free project publish');

  -- ============================================================ 3. config whitelist
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"evil":true}'')', prop), '22023', 'unknown top key');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"sections":{"x":true}}'')', prop), '22023', 'unknown section');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"privacy":{"hide_price":"yes"}}'')', prop), '22023', 'non-boolean privacy');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"money":"lots"}'')', prop), '22023', 'bad money');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"purpose":"x"}'')', prop), '22023', 'bad purpose');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"attachments":"all"}'')', prop), '22023', 'bad attachments');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_home_report(%L, ''{"project_ids":["nope"]}'')', prop), '22023', 'bad project id');
  perform pg_temp.expect(a, 'authenticated', format('select public.build_project_page(%L, ''{"evil":true}'')', pj), '22023', 'project config key');

  -- ============================================================ 4. user B cannot touch A's data
  perform pg_temp.expect(b, 'authenticated', format('select public.build_home_report(%L, %s)', prop, base), 'P0002', 'B build A property');
  perform pg_temp.expect(b, 'authenticated', format('select public.publish_home_report(%L, %s)', prop, base), 'P0002', 'B publish A property');
  perform pg_temp.expect(b, 'authenticated', format('select public.build_project_page(%L, ''{}'')', pj), 'P0002', 'B build A project');
  perform pg_temp.expect(b, 'authenticated', format('select public.publish_project_link(%L, ''{}'')', pj), 'P0002', 'B publish A project');

  -- ============================================================ 5. builder: exclusions, redaction, money
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %s)', prop, base));
  t := s::text;
  foreach w in array forbidden loop
    if position(w in t) > 0 then raise exception 'FAIL: builder output contains %', w; end if;
  end loop;
  if position(chr(8226) || chr(8226) || chr(8226) || chr(8226) || '6789' in t) = 0 then
    raise exception 'FAIL: serial not masked to last 4'; end if;
  if (select array_agg(k order by k) from jsonb_object_keys(s) k) <>
     array['belongings','config','documents','emergency','generated_on','glance','improvements','kind','log','property','systems','version'] then
    raise exception 'FAIL: unexpected top-level keys %', (select array_agg(k) from jsonb_object_keys(s) k); end if;
  if s -> 'emergency' <> 'null'::jsonb then raise exception 'FAIL: emergency present when off'; end if;
  if s #>> '{documents,items,0,title}' <> 'Furnace warranty' or jsonb_array_length(s #> '{documents,items}') <> 1 then
    raise exception 'FAIL: documents list must hold only the eligible live warranty doc: %', s -> 'documents'; end if;
  if s #> '{documents,items,0}' ? 'file_path' then raise exception 'FAIL: file_path leaked in list mode'; end if;
  if jsonb_array_length(s #> '{improvements,items}') <> 1 then raise exception 'FAIL: only the picked project goes in'; end if;
  if s #>> '{improvements,items,0,pair,before_path}' <> 'u/p/before.jpg' then raise exception 'FAIL: before/after pair missing'; end if;
  if (s #>> '{improvements,items,0,cost}')::numeric <> 2240 then raise exception 'FAIL: totals mode must keep project total'; end if;
  if s #> '{improvements,items,0,contractors}' <> '["Bob Plumbing"]'::jsonb then
    raise exception 'FAIL: contractors %', s #> '{improvements,items,0,contractors}'; end if;
  if s #> '{log,entries,0}' -> 'cost' <> 'null'::jsonb then raise exception 'FAIL: totals mode leaked per-entry cost'; end if;
  if s #> '{property}' ? 'purchase_price' then raise exception 'FAIL: purchase price present'; end if;
  if (s #>> '{glance,tasks_total}')::int < 1 or (s #>> '{glance,tasks_on_time}')::int < 1 then
    raise exception 'FAIL: on-time numbers %', s -> 'glance'; end if;
  if (s #>> '{glance,improvements_count}')::int <> 1 or (s #>> '{glance,improvements_spent}')::numeric <> 2240 then
    raise exception 'FAIL: improvements glance %', s -> 'glance'; end if;
  if s #>> '{glance,worth_knowing,0,band}' not in ('end_of_life', 'past') then
    raise exception 'FAIL: worth knowing %', s #> '{glance,worth_knowing}'; end if;
  if (s #>> '{glance,warranties_active}')::int <> 1 then raise exception 'FAIL: warranties_active'; end if;

  -- money: every shows the entry cost, none shows no amounts anywhere
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %L::jsonb)', prop,
         jsonb_build_object('money', 'every', 'sections', jsonb_build_object('log', true), 'project_ids', jsonb_build_array(pj))));
  if (s #>> '{log,entries,0,cost}')::numeric <> 100 then raise exception 'FAIL: every-cost mode lost entry cost'; end if;
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %L::jsonb)', prop,
         jsonb_build_object('money', 'none', 'sections', jsonb_build_object('log', true), 'project_ids', jsonb_build_array(pj))));
  t := s::text;
  if position('2240' in t) > 0 or position('1600' in t) > 0 or s #> '{log,entries,0}' -> 'cost' <> 'null'::jsonb
     or s #> '{improvements,items,0}' -> 'cost' <> 'null'::jsonb then
    raise exception 'FAIL: money none leaked an amount'; end if;

  -- purchase price: only purpose "me" with hide_price off; down payment never
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %L::jsonb)', prop,
         jsonb_build_object('purpose', 'me', 'privacy', jsonb_build_object('hide_price', false, 'mask_serials', false))));
  if (s #>> '{property,purchase_price}')::numeric <> 412345.67 then raise exception 'FAIL: me/hide_price off should show price'; end if;
  if position('98765' in s::text) > 0 then raise exception 'FAIL: down payment leaked'; end if;
  if position('SN123456789' in s::text) = 0 then raise exception 'FAIL: mask_serials off in a private PDF should show serial'; end if;
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %L::jsonb)', prop,
         jsonb_build_object('purpose', 'sell', 'privacy', jsonb_build_object('hide_price', false))));
  if s #> '{property}' ? 'purchase_price' then raise exception 'FAIL: price shown for non-me purpose'; end if;

  -- emergency (PDF only): masked policy, no phones, no names when owner_label
  s := pg_temp.q(a, 'authenticated', format('select public.build_home_report(%L, %L::jsonb)', prop,
         jsonb_build_object('sections', jsonb_build_object('emergency', true), 'privacy', jsonb_build_object('owner_label', true))));
  t := s::text;
  if position('POLICY123456' in t) > 0 or position('555-' in t) > 0 or position('PERSONNAME' in t) > 0 then
    raise exception 'FAIL: emergency section leaked'; end if;
  if s #>> '{emergency,insurance,policy}' <> chr(8226) || chr(8226) || chr(8226) || chr(8226) || '3456' then
    raise exception 'FAIL: policy mask'; end if;
  if s #>> '{emergency,contacts,0,company}' <> 'Bob Plumbing' or jsonb_array_length(s #> '{emergency,shutoffs}') <> 1 then
    raise exception 'FAIL: emergency content'; end if;

  -- project page: next-time notes only on explicit switch; city only
  s := pg_temp.q(a, 'authenticated', format('select public.build_project_page(%L, ''{}'')', pj));
  t := s::text;
  if position('SECRETNEXT' in t) > 0 or position('Elm Hollow' in t) > 0 or position('99999' in t) > 0 or position('555-' in t) > 0 then
    raise exception 'FAIL: project page leaked'; end if;
  if s #>> '{property,city}' <> 'Springfield' then raise exception 'FAIL: project page city'; end if;
  s := pg_temp.q(a, 'authenticated', format('select public.build_project_page(%L, ''{"show_next_time":true,"show_cost":true}'')', pj));
  if s #>> '{project,next_time_notes}' <> 'SECRETNEXT' or (s #>> '{project,cost}')::numeric <> 2240 then
    raise exception 'FAIL: project page switches'; end if;

  -- ============================================================ 6. publish
  perform pg_temp.expect(a, 'authenticated',
    format('select public.publish_home_report(%L, ''{"sections":{"emergency":true}}'')', prop), 'KL303', 'emergency on a link');
  pub := pg_temp.q(a, 'authenticated', format('select public.publish_home_report(%L, %L::jsonb, ''live'', ''days30'', null)', prop,
           jsonb_build_object('purpose', 'me', 'privacy', jsonb_build_object('hide_price', false, 'mask_serials', false),
                              'sections', jsonb_build_object('systems', true), 'project_ids', jsonb_build_array(pj))));
  rid := (pub ->> 'id')::uuid; tok := pub ->> 'link_token'; code := pub ->> 'code';
  if length(tok) <> 22 or tok !~ '^[A-Za-z0-9_-]{22}$' then raise exception 'FAIL: token shape %', tok; end if;
  if code !~ '^[0-9A-HJKMNP-TV-Z]{5}$' then raise exception 'FAIL: code shape %', code; end if;
  t := (pub -> 'snapshot')::text;
  foreach w in array forbidden loop
    if position(w in t) > 0 then raise exception 'FAIL: published snapshot contains % (link must hide price/serials)', w; end if;
  end loop;
  if pub ->> 'snapshot_hash' <> public.report_snapshot_hash(pub -> 'snapshot') then raise exception 'FAIL: hash mismatch'; end if;
  if (pub ->> 'pdf_stale')::boolean is not true then raise exception 'FAIL: new report should need a PDF'; end if;
  -- republish keeps the same link; hash is stable for unchanged data
  pub2 := pg_temp.q(a, 'authenticated', format('select public.publish_home_report(%L, %L::jsonb, ''live'', ''days30'', null)', prop,
           jsonb_build_object('purpose', 'me', 'privacy', jsonb_build_object('hide_price', false, 'mask_serials', false),
                              'sections', jsonb_build_object('systems', true), 'project_ids', jsonb_build_array(pj))));
  if pub2 ->> 'id' <> pub ->> 'id' or pub2 ->> 'link_token' <> tok then raise exception 'FAIL: republish changed the link'; end if;
  if pub2 ->> 'snapshot_hash' <> pub ->> 'snapshot_hash' then raise exception 'FAIL: hash unstable'; end if;
  select count(*) into n from home_reports where property_id = prop and kind = 'home' and revoked_at is null;
  if n <> 1 then raise exception 'FAIL: % active reports for one property', n; end if;
  -- one active per property is also a database rule
  begin
    insert into home_reports (user_id, property_id, kind, code, link_token, snapshot, snapshot_hash)
      values (a, prop, 'home', 'ZZZZZ', 'abcdefghijklmnopqrstuv', '{}', 'h');
    raise exception 'FAIL: second active report allowed';
  exception when unique_violation then null; end;
  -- B cannot see or revoke A's report
  r := pg_temp.q(b, 'authenticated', 'select count(*) from public.home_reports');
  if (r #>> '{}')::int <> 0 then raise exception 'FAIL: B can read A reports'; end if;
  perform pg_temp.expect(b, 'authenticated', format('select public.revoke_home_report(%L)', rid), 'P0002', 'B revoke A report');
  perform pg_temp.expect(b, 'authenticated', format('select public.update_report_link(%L, ''frozen'')', rid), 'P0002', 'B update A report');
  perform pg_temp.expect(b, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1000, %L)', rid, b::text || '/' || rid::text || '/report.pdf', pub ->> 'snapshot_hash'), 'P0002', 'B attach to A report');
  -- A can read own row
  r := pg_temp.q(a, 'authenticated', format('select count(*) from public.home_reports where id = %L', rid));
  if (r #>> '{}')::int <> 1 then raise exception 'FAIL: owner cannot read own report'; end if;

  -- ============================================================ 7. attach_report_pdf
  perform pg_temp.expect(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1000, ''deadbeef'')', rid, a::text || '/' || rid::text || '/report.pdf'), 'KL302', 'stale/wrong hash');
  perform pg_temp.expect(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1000, %L)', rid, a::text || '/other/report.pdf', pub ->> 'snapshot_hash'), '22023', 'wrong path');
  perform pg_temp.expect(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 0, 1000, %L)', rid, a::text || '/' || rid::text || '/report.pdf', pub ->> 'snapshot_hash'), '22023', 'zero pages');
  r := pg_temp.q(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1200000, %L)', rid, a::text || '/' || rid::text || '/report.pdf', pub ->> 'snapshot_hash'));
  if (r ->> 'pdf_pages')::int <> 3 or (r ->> 'pdf_stale')::boolean then raise exception 'FAIL: attach %', r; end if;
  -- data changes, owner republishes: the old PDF hash is now stale
  insert into item_service_log (property_id, user_id, system_id, kind, service_date, title)
    values (prop, a, sysid, 'service', current_date, 'New service entry');
  pub2 := pg_temp.q(a, 'authenticated', format('select public.publish_home_report(%L, %L::jsonb, ''live'', ''days30'', null)', prop,
           jsonb_build_object('purpose', 'me', 'privacy', jsonb_build_object('hide_price', false, 'mask_serials', false),
                              'sections', jsonb_build_object('systems', true), 'project_ids', jsonb_build_array(pj))));
  if pub2 ->> 'snapshot_hash' = pub ->> 'snapshot_hash' then raise exception 'FAIL: hash should change with data'; end if;
  if (pub2 ->> 'pdf_stale')::boolean is not true then raise exception 'FAIL: pdf should be stale after republish'; end if;
  perform pg_temp.expect(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1200000, %L)', rid, a::text || '/' || rid::text || '/report.pdf', pub ->> 'snapshot_hash'), 'KL302', 'stale hash after republish');
  r := pg_temp.q(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 4, 1300000, %L)', rid, a::text || '/' || rid::text || '/report.pdf', pub2 ->> 'snapshot_hash'));
  if (r ->> 'pdf_pages')::int <> 4 then raise exception 'FAIL: reattach'; end if;

  -- ============================================================ 8. update link
  r := pg_temp.q(a, 'authenticated', format('select public.update_report_link(%L, ''frozen'', ''never'', null)', rid));
  if r ->> 'mode' <> 'frozen' or r ->> 'expires_at' is not null then raise exception 'FAIL: update never %', r; end if;
  perform pg_temp.expect(a, 'authenticated', format('select public.update_report_link(%L, null, ''closing'', null)', rid), '22023', 'closing without date');
  perform pg_temp.expect(a, 'authenticated', format('select public.update_report_link(%L, ''bogus'')', rid), '22023', 'bad mode');
  r := pg_temp.q(a, 'authenticated', format('select public.update_report_link(%L, null, ''closing'', %L)', rid, current_date + 10));
  if (r ->> 'expires_at')::timestamptz <> ((current_date + 17)::timestamptz) then raise exception 'FAIL: closing + 7 days %', r; end if;
  perform pg_temp.expect(f, 'authenticated', format('select public.update_report_link(%L, ''live'')', rid), 'P0002', 'free user update A report');

  -- ============================================================ 9. lookups hide revoked / expired / pending deletion
  r := pg_temp.q(a, 'authenticated', format('select public.update_report_link(%L, ''live'', ''days30'', null)', rid));
  r := pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', tok));
  if r ->> 'status' <> 'active' or r ->> 'pdf_path' <> a::text || '/' || rid::text || '/report.pdf' or r ->> 'file_name' <> '1428-Elm-Hollow-Ln-Home-History.pdf' then
    raise exception 'FAIL: active lookup %', r; end if;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_code(%L)', 'ks-' || lower(code)));
  if r ->> 'status' <> 'active' or r ->> 'city' <> 'Springfield' or position('Elm' in r::text) > 0 or position('1428' in r::text) > 0 then
    raise exception 'FAIL: code lookup (city only) %', r; end if;
  if pg_temp.q(null, 'service_role', 'select public.report_for_link(''AAAAAAAAAAAAAAAAAAAAAA'')') <> 'null'::jsonb then
    raise exception 'FAIL: unknown token should be null'; end if;
  -- view counting
  perform pg_temp.q(null, 'service_role', format('select public.record_report_view(%L)::text', rid));
  select view_count into n from home_reports where id = rid;
  if n <> 1 then raise exception 'FAIL: view count %', n; end if;
  -- rate limit
  if (pg_temp.q(null, 'service_role', 'select public.report_rate_hit(''t1'', 2)') #>> '{}') <> 'true'
     or (pg_temp.q(null, 'service_role', 'select public.report_rate_hit(''t1'', 2)') #>> '{}') <> 'true'
     or (pg_temp.q(null, 'service_role', 'select public.report_rate_hit(''t1'', 2)') #>> '{}') <> 'false' then
    raise exception 'FAIL: rate limit'; end if;
  if length(pg_temp.q(null, 'service_role', 'select public.report_ip_salt()') #>> '{}') <> 64 then raise exception 'FAIL: ip salt'; end if;
  -- expired
  update home_reports set expires_at = now() - interval '1 minute' where id = rid;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', tok));
  if r ->> 'status' <> 'gone' or r ->> 'reason' <> 'expired' or r ? 'pdf_path' then raise exception 'FAIL: expired lookup %', r; end if;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_code(%L)', code));
  if r ->> 'status' <> 'expired' or r ? 'city' then raise exception 'FAIL: expired code lookup %', r; end if;
  perform pg_temp.q(null, 'service_role', format('select public.record_report_view(%L)::text', rid));
  select view_count into n from home_reports where id = rid;
  if n <> 1 then raise exception 'FAIL: expired link counted a view'; end if;
  update home_reports set expires_at = null where id = rid;
  -- pending deletion hides the owner's links at once
  update profiles set account_status = 'pending_deletion' where id = a;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', tok));
  if r ->> 'status' <> 'gone' or r ? 'pdf_path' then raise exception 'FAIL: pending-deletion link %', r; end if;
  if pg_temp.q(null, 'service_role', format('select public.report_for_code(%L)', code)) <> 'null'::jsonb then
    raise exception 'FAIL: pending-deletion code lookup should be null'; end if;
  update profiles set account_status = 'active' where id = a;
  -- revoke: Premium not needed, idempotent, new token on re-share
  update profiles set subscription_tier = 'free' where id = a;
  if (pg_temp.q(a, 'authenticated', format('select public.revoke_home_report(%L)', rid)) #>> '{}') <> 'true' then
    raise exception 'FAIL: revoke'; end if;
  perform pg_temp.q(a, 'authenticated', format('select public.revoke_home_report(%L)', rid));
  update profiles set subscription_tier = 'premium' where id = a;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', tok));
  if r ->> 'status' <> 'gone' or r ->> 'reason' <> 'revoked' or r ? 'pdf_path' then raise exception 'FAIL: revoked lookup %', r; end if;
  r := pg_temp.q(null, 'service_role', format('select public.report_for_code(%L)', code));
  if r ->> 'status' <> 'turned_off' or r ? 'city' then raise exception 'FAIL: revoked code lookup %', r; end if;
  perform pg_temp.expect(a, 'authenticated',
    format('select public.attach_report_pdf(%L, %L, 3, 1000, %L)', rid, a::text || '/' || rid::text || '/report.pdf', pub2 ->> 'snapshot_hash'), 'P0002', 'attach to revoked');
  pub := pg_temp.q(a, 'authenticated', format('select public.publish_home_report(%L, ''{}'', ''frozen'', ''never'', null)', prop));
  if pub ->> 'link_token' = tok or pub ->> 'id' = rid::text then raise exception 'FAIL: re-share must create a new link'; end if;
  if pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', tok)) ->> 'status' <> 'gone' then
    raise exception 'FAIL: old token revived'; end if;
  select count(*) into n from home_reports where property_id = prop and kind = 'home' and revoked_at is null;
  if n <> 1 then raise exception 'FAIL: one active after re-share, got %', n; end if;
  if pg_temp.q(null, 'service_role', format('select public.report_for_link(%L)', pub ->> 'link_token')) ->> 'status' <> 'not_ready' then
    raise exception 'FAIL: link without a PDF should be not_ready'; end if;

  -- ============================================================ 10. one-project link + cascade
  pjl := pg_temp.q(a, 'authenticated', format('select public.publish_project_link(%L, ''{}'', ''days30'', null)', pj));
  if pjl ->> 'kind' <> 'project' or pjl ->> 'mode' <> 'frozen' or position('SECRETNEXT' in (pjl -> 'snapshot')::text) > 0
     or position('Elm' in (pjl -> 'snapshot')::text) > 0 then raise exception 'FAIL: project link %', pjl; end if;
  r := pg_temp.q(a, 'authenticated', format('select public.publish_project_link(%L, ''{"show_cost":true}'', ''days30'', null)', pj));
  if r ->> 'id' <> pjl ->> 'id' then raise exception 'FAIL: project republish should keep the link'; end if;
  perform pg_temp.expect(a, 'authenticated', format('select public.update_report_link(%L, ''live'')', pjl ->> 'id'), '22023', 'project link cannot be live');
  delete from projects where id = pj;
  select count(*) into n from home_reports where project_id = pj;
  if n <> 0 then raise exception 'FAIL: project delete did not cascade'; end if;
  select count(*) into n from home_reports where property_id = prop;
  if n < 1 then raise exception 'FAIL: home reports should survive a project delete'; end if;
  delete from properties where id = prop;
  select count(*) into n from home_reports where property_id = prop;
  if n <> 0 then raise exception 'FAIL: property delete did not cascade'; end if;

  -- ============================================================ 11. storage + advisor-visible objects
  if not exists (select 1 from storage.buckets where id = 'reports' and public = false and file_size_limit = 26214400
                 and allowed_mime_types @> array['application/pdf']) then
    raise exception 'FAIL: reports bucket'; end if;
  select count(*) into n from pg_policies where schemaname = 'storage' and tablename = 'objects'
     and policyname in ('Users can read own reports', 'Users can upload own reports',
                        'Users can replace own reports', 'Users can delete own reports');
  if n <> 4 then raise exception 'FAIL: storage policies (%)', n; end if;
  if not exists (select 1 from pg_class where relname = 'home_reports' and relrowsecurity) then raise exception 'FAIL: RLS off'; end if;
  if not exists (select 1 from pg_class where relname = 'report_rate_limits' and relrowsecurity) then raise exception 'FAIL: RLS off (limits)'; end if;
  if not exists (select 1 from cron.job where jobname = 'report-rate-limits-prune') then raise exception 'FAIL: prune cron'; end if;
end $$;

rollback;
select 'PASS';
