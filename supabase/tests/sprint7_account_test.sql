-- Sprint 7 account backend: column locks, deletion RPCs, summary, export
-- rate limit, execute grants, free-limit triggers. Safe anywhere (BEGIN ... ROLLBACK).
-- Needs two users with a profile; the limit-trigger section needs migration
-- 20261118120400 and uses throw-away users. Raise exceptions carry the message.
begin;

do $$
declare
  u1 uuid; u2 uuid; r jsonb; d timestamptz; d2 timestamptz; n int; c text; ok boolean; ex_code text;
  fn text;
begin
  select id into u1 from profiles order by created_at limit 1;
  select id into u2 from profiles where id <> u1 order by created_at limit 1;
  if u2 is null then raise exception 'SKIP: needs two profiles'; end if;

  -- 1. Billing / account columns are not client-writable
  perform set_config('request.jwt.claims', json_build_object('sub', u1, 'role', 'authenticated')::text, true);
  set local role authenticated;
  foreach c in array array[
    'subscription_tier = ''premium''', 'trial_ends_at = now() + interval ''9 days''',
    'trial_started_at = now()', 'subscription_id = ''x''', 'account_status = ''deactivated''',
    'deletion_requested_at = now()', 'deletion_scheduled_at = now()',
    'subscription_expires_at = now() + interval ''1 year''', 'subscription_period = ''trial''',
    'subscription_product_id = ''x''', 'subscription_store = ''APP_STORE'''
  ] loop
    ok := false;
    begin
      execute format('update public.profiles set %s where id = %L', c, u1);
    exception when insufficient_privilege then ok := true;
    end;
    if not ok then raise exception 'FAIL: client could write profiles.%', c; end if;
  end loop;
  -- subscription_events: no client access at all
  ok := false;
  begin perform 1 from public.subscription_events limit 1;
  exception when insufficient_privilege then ok := true; end;
  if not ok then raise exception 'FAIL: client can read subscription_events'; end if;
  reset role;

  -- 2. Deletion request / cancel affect only auth.uid()
  perform set_config('request.jwt.claims', json_build_object('sub', u1, 'role', 'authenticated')::text, true);
  set local role authenticated;
  d := public.request_account_deletion();
  d2 := public.request_account_deletion();
  reset role;
  if abs(extract(epoch from (d - (now() + interval '30 days')))) > 120 then
    raise exception 'FAIL: scheduled date is not now()+30 days: %', d; end if;
  if d2 <> d then raise exception 'FAIL: second request moved the schedule'; end if;
  if (select account_status::text from profiles where id = u1) <> 'pending_deletion' then
    raise exception 'FAIL: u1 not pending_deletion'; end if;
  if (select account_status::text from profiles where id = u2) = 'pending_deletion' then
    raise exception 'FAIL: u2 was affected by u1 deletion request'; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', u2, 'role', 'authenticated')::text, true);
  set local role authenticated;
  if public.cancel_account_deletion() then raise exception 'FAIL: u2 cancel restored something'; end if;
  reset role;
  if (select account_status::text from profiles where id = u1) <> 'pending_deletion' then
    raise exception 'FAIL: u2 cancel changed u1'; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', u1, 'role', 'authenticated')::text, true);
  set local role authenticated;
  if not public.cancel_account_deletion() then raise exception 'FAIL: u1 cancel returned false'; end if;
  if public.cancel_account_deletion() then raise exception 'FAIL: second cancel returned true'; end if;
  reset role;
  select deletion_scheduled_at into d2 from profiles where id = u1;
  if d2 is not null or (select account_status::text from profiles where id = u1) <> 'active' then
    raise exception 'FAIL: cancel did not clear deletion fields'; end if;

  -- 3. anon / PUBLIC cannot execute any new function
  foreach fn in array array[
    'public.get_account_summary()', 'public.request_account_deletion()',
    'public.cancel_account_deletion()', 'public.request_data_export(text)',
    'public.internal_cron_secret_ok(text)'
  ] loop
    if has_function_privilege('anon', fn, 'execute') then raise exception 'FAIL: anon can execute %', fn; end if;
  end loop;
  if has_function_privilege('authenticated', 'public.internal_cron_secret_ok(text)', 'execute') then
    raise exception 'FAIL: authenticated can execute internal_cron_secret_ok'; end if;
  if to_regprocedure('public.is_premium(uuid)') is not null then
    if has_function_privilege('anon', 'public.is_premium(uuid)', 'execute')
       or has_function_privilege('authenticated', 'public.is_premium(uuid)', 'execute') then
      raise exception 'FAIL: is_premium callable by client roles'; end if;
  end if;

  -- 4. get_account_summary returns only own counts
  perform set_config('request.jwt.claims', json_build_object('sub', u1, 'role', 'authenticated')::text, true);
  set local role authenticated;
  r := public.get_account_summary();
  reset role;
  if (r->>'documents_count')::int <> (select count(*) from documents where user_id = u1 and deleted_at is null) then
    raise exception 'FAIL: documents_count not own'; end if;
  if (r->>'emergency_contacts_count')::int <> (select count(*) from emergency_contacts where user_id = u1) then
    raise exception 'FAIL: contacts count not own'; end if;
  if (r->>'projects_count')::int <> (select count(*) from projects where user_id = u1 and deleted_at is null) then
    raise exception 'FAIL: projects_count not own'; end if;
  if (r->>'task_completions_count')::int <> (select count(*) from task_completions where user_id = u1) then
    raise exception 'FAIL: completions count not own'; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', u2, 'role', 'authenticated')::text, true);
  set local role authenticated;
  r := public.get_account_summary();
  reset role;
  if (r->>'documents_count')::int <> (select count(*) from documents where user_id = u2 and deleted_at is null) then
    raise exception 'FAIL: u2 documents_count not own'; end if;
  if (r->>'systems_count')::int <> (select count(*) from systems where user_id = u2 and deleted_at is null) then
    raise exception 'FAIL: u2 systems_count not own'; end if;

  -- 5. Export requests: one open, one per 24 h, owner-only reads, no direct inserts
  perform set_config('request.jwt.claims', json_build_object('sub', u2, 'role', 'authenticated')::text, true);
  set local role authenticated;
  r := public.request_data_export('full');
  if r->>'status' <> 'requested' then raise exception 'FAIL: export not requested'; end if;
  ok := false;
  begin perform public.request_data_export('full');
  exception when others then get stacked diagnostics ex_code = returned_sqlstate; ok := ex_code = 'KL201'; end;
  if not ok then raise exception 'FAIL: second open export should raise KL201 (got %)', ex_code; end if;
  ok := false;
  begin insert into public.data_export_requests (user_id) values (u2);
  exception when insufficient_privilege then ok := true; end;
  if not ok then raise exception 'FAIL: client inserted an export row directly'; end if;
  reset role;
  update data_export_requests set status = 'ready' where user_id = u2;
  insert into data_export_requests (user_id, status) values (u1, 'ready');
  perform set_config('request.jwt.claims', json_build_object('sub', u2, 'role', 'authenticated')::text, true);
  set local role authenticated;
  ok := false;
  begin perform public.request_data_export('full');
  exception when others then get stacked diagnostics ex_code = returned_sqlstate; ok := ex_code = 'KL202'; end;
  if not ok then raise exception 'FAIL: export within 24h should raise KL202 (got %)', ex_code; end if;
  select count(*) into n from public.data_export_requests where user_id = u1;
  if n <> 0 then raise exception 'FAIL: u2 can read u1 export requests'; end if;
  reset role;
  update data_export_requests set requested_at = now() - interval '25 hours' where user_id = u2;
  perform set_config('request.jwt.claims', json_build_object('sub', u2, 'role', 'authenticated')::text, true);
  set local role authenticated;
  r := public.request_data_export('documents');
  reset role;
  if r->>'kind' <> 'documents' then raise exception 'FAIL: export after 25h not allowed'; end if;

  -- 6. Free-limit triggers (only once migration 20261118120400 is applied)
  if to_regprocedure('public.enforce_free_limit()') is null then
    raise notice 'SKIP: free-limit triggers not applied yet';
  else
    declare
      t uuid := gen_random_uuid(); tp uuid := gen_random_uuid(); pr uuid := gen_random_uuid();
      cat uuid; dtype uuid; i int;
    begin
      select id, category_id into dtype, cat from document_types limit 1;
      insert into auth.users (id, email, aud, role) values (t, 'limit-test-' || t || '@example.invalid', 'authenticated', 'authenticated')
        on conflict do nothing;
      insert into profiles (id, display_name, email) values (t, 'limit test', 'limit-test-' || t || '@example.invalid')
        on conflict (id) do nothing;
      insert into auth.users (id, email, aud, role) values (tp, 'limit-test-' || tp || '@example.invalid', 'authenticated', 'authenticated')
        on conflict do nothing;
      insert into profiles (id, display_name, email, subscription_tier) values (tp, 'limit test premium', 'limit-test-' || tp || '@example.invalid', 'premium')
        on conflict (id) do update set subscription_tier = 'premium';
      update profiles set subscription_tier = 'free' where id = t;
      -- property rows are created as postgres (bypass), one per user
      insert into properties (id, user_id, address_line1, city, state, zip_code)
        values (pr, t, '1 Test St', 'Testville', 'TX', '75001');
      declare prp uuid := gen_random_uuid(); begin
        insert into properties (id, user_id, address_line1, city, state, zip_code)
          values (prp, tp, '1 Test St', 'Testville', 'TX', '75001');

        -- free user: 25 documents ok, 26th blocked
        for i in 1..25 loop
          insert into documents (property_id, user_id, name, category_id, document_type_id, file_path)
            values (pr, t, 'd' || i, cat, dtype, t || '/' || pr || '/' || i || '.pdf');
        end loop;
        perform set_config('request.jwt.claims', json_build_object('sub', t, 'role', 'authenticated')::text, true);
        set local role authenticated;
        ok := false;
        begin
          insert into documents (property_id, user_id, name, category_id, document_type_id, file_path)
            values (pr, t, 'd26', cat, dtype, t || '/' || pr || '/26.pdf');
        exception when sqlstate 'KL001' then ok := true; end;
        if not ok then raise exception 'FAIL: 26th document not blocked'; end if;
        -- projects: 2 ok (as authenticated), 3rd blocked
        insert into projects (property_id, user_id, name, project_type) values (pr, t, 'p1', 'general_renovation');
        insert into projects (property_id, user_id, name, project_type) values (pr, t, 'p2', 'general_renovation');
        ok := false;
        begin insert into projects (property_id, user_id, name, project_type) values (pr, t, 'p3', 'general_renovation');
        exception when sqlstate 'KL001' then ok := true; end;
        if not ok then raise exception 'FAIL: 3rd project not blocked'; end if;
        -- contacts: 10 ok, 11th blocked
        for i in 1..10 loop
          insert into emergency_contacts (property_id, user_id, name, category, phone_primary)
            values (pr, t, 'c' || i, 'plumber', '5551230000');
        end loop;
        ok := false;
        begin insert into emergency_contacts (property_id, user_id, name, category, phone_primary)
          values (pr, t, 'c11', 'plumber', '5551230000');
        exception when sqlstate 'KL001' then ok := true; end;
        if not ok then raise exception 'FAIL: 11th contact not blocked'; end if;
        reset role;

        -- premium user is not blocked
        perform set_config('request.jwt.claims', json_build_object('sub', tp, 'role', 'authenticated')::text, true);
        set local role authenticated;
        for i in 1..3 loop
          insert into projects (property_id, user_id, name, project_type) values (prp, tp, 'p' || i, 'general_renovation');
        end loop;
        reset role;
      end;
    end;
  end if;
end $$;

rollback;
select 'PASS';
