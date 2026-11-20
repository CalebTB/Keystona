-- Tests for migrations 20261120120000..120500 (persistence audit fixes).
-- Safe anywhere: BEGIN ... ROLLBACK. Needs the seeded dev@keystona.app account
-- (supabase/seed). Via the Supabase MCP only the LAST statement's result comes
-- back, so a failure raises an exception and success ends with `select 'PASS'`.
begin;

do $$
declare
  a uuid; prop uuid; sys uuid; app uuid; t1 uuid; t2 uuid; t_own uuid;
  ec uuid; pj uuid; cat uuid; target uuid; doc_live uuid; doc_dead uuid;
  moved uuid[]; n int; v text; ok boolean;
begin
  select id into a from public.profiles where email = 'dev@keystona.app';
  if a is null then raise exception 'SKIP: seed dev@keystona.app first'; end if;
  select id into prop from public.properties where user_id = a and deleted_at is null;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);

  -- 1. completion-photos bucket: private, with four owner policies.
  if not exists (select 1 from storage.buckets where id = 'completion-photos' and not public) then
    raise exception 'FAIL: completion-photos bucket missing or public'; end if;
  select count(*) into n from pg_policies where schemaname = 'storage'
     and policyname like '%own completion photos';
  if n <> 4 then raise exception 'FAIL: completion-photos policies (%)', n; end if;

  -- 2. A contact hired on a project cannot be deleted; the contractor row survives.
  insert into public.emergency_contacts (property_id, user_id, name, category, phone_primary)
    values (prop, a, 'Test contractor', 'other', '555') returning id into ec;
  insert into public.projects (property_id, user_id, name) values (prop, a, 'Test project') returning id into pj;
  insert into public.project_contractors (project_id, contact_id, user_id, contract_amount) values (pj, ec, a, 1000);
  ok := false;
  begin
    delete from public.emergency_contacts where id = ec;
  exception when foreign_key_violation then ok := true; end;
  if not ok then raise exception 'FAIL: contact on a project was deleted'; end if;
  if not exists (select 1 from public.project_contractors where contact_id = ec) then
    raise exception 'FAIL: contractor row lost'; end if;

  -- 3. Sign-up name lands in profiles.
  if (select display_name from public.profiles where id = a) is distinct from 'Caleb (dev)' then
    raise exception 'FAIL: display_name not set (%)', (select display_name from public.profiles where id = a); end if;
  if position('display_name' in (select pg_get_functiondef('public.handle_new_user()'::regprocedure))) = 0 then
    raise exception 'FAIL: handle_new_user does not copy the name'; end if;

  -- 4. Deleting a system hides its live tasks; restore brings back only those.
  insert into public.systems (property_id, user_id, category, system_type, name)
    values (prop, a, 'hvac', 'furnace', 'Test furnace') returning id into sys;
  insert into public.maintenance_tasks (property_id, user_id, name, category, due_date, linked_system_id)
    values (prop, a, 'Linked A', 'hvac', current_date + 5, sys) returning id into t1;
  insert into public.maintenance_tasks (property_id, user_id, name, category, due_date, linked_system_id)
    values (prop, a, 'Linked B', 'hvac', current_date + 9, sys) returning id into t2;
  insert into public.maintenance_tasks (property_id, user_id, name, category, due_date, linked_system_id, deleted_at)
    values (prop, a, 'Deleted on its own', 'hvac', current_date, sys, now() - interval '1 day') returning id into t_own;
  perform public.soft_delete_system(sys);
  select count(*) into n from public.maintenance_tasks where id in (t1, t2) and deleted_at is not null;
  if n <> 2 then raise exception 'FAIL: system delete left % tasks live', 2 - n; end if;
  perform public.restore_system(sys);
  select count(*) into n from public.maintenance_tasks where id in (t1, t2) and deleted_at is null;
  if n <> 2 then raise exception 'FAIL: restore brought back % of 2 tasks', n; end if;
  if (select deleted_at from public.maintenance_tasks where id = t_own) is null then
    raise exception 'FAIL: restore revived a task deleted separately'; end if;
  -- appliance: same behaviour
  insert into public.appliances (property_id, user_id, category, appliance_type, name)
    values (prop, a, 'kitchen', 'dishwasher', 'Test dishwasher') returning id into app;
  insert into public.maintenance_tasks (property_id, user_id, name, category, due_date, linked_appliance_id)
    values (prop, a, 'Linked C', 'interior', current_date + 3, app) returning id into t1;
  perform public.soft_delete_appliance(app);
  if (select deleted_at from public.maintenance_tasks where id = t1) is null then
    raise exception 'FAIL: appliance delete left its task live'; end if;
  perform public.restore_appliance(app);
  if (select deleted_at from public.maintenance_tasks where id = t1) is not null then
    raise exception 'FAIL: appliance restore did not bring the task back'; end if;

  -- 5. delete_document_category moves live AND deleted documents, then deletes.
  insert into public.document_categories (user_id, name, is_system) values (a, 'Test category', false) returning id into cat;
  select id into target from public.document_categories where is_system and name = 'Ownership Documents';
  insert into public.documents (property_id, user_id, name, category_id, file_path)
    values (prop, a, 'Live doc', cat, a::text || '/x.pdf') returning id into doc_live;
  insert into public.documents (property_id, user_id, name, category_id, file_path, deleted_at)
    values (prop, a, 'Deleted doc', cat, a::text || '/y.pdf', now()) returning id into doc_dead;
  moved := public.delete_document_category(cat, target);
  if moved <> array[doc_live] then raise exception 'FAIL: moved ids %', moved; end if;
  if exists (select 1 from public.document_categories where id = cat) then raise exception 'FAIL: category kept'; end if;
  if (select category_id from public.documents where id = doc_dead) <> target then
    raise exception 'FAIL: deleted document not moved'; end if;
  ok := false;
  begin
    perform public.delete_document_category(target, target);
  exception when sqlstate 'P0002' then ok := true; end;
  if not ok then raise exception 'FAIL: system category deletable'; end if;
  if has_function_privilege('anon', 'public.delete_document_category(uuid, uuid)', 'execute') then
    raise exception 'FAIL: anon can call delete_document_category'; end if;

  -- 6. One shutoff per utility per home.
  ok := false;
  begin
    insert into public.utility_shutoffs (property_id, user_id, utility_type, location_description)
      values (prop, a, 'water', 'second water row');
  exception when unique_violation then ok := true; end;
  if not ok then raise exception 'FAIL: second water shutoff allowed'; end if;
end $$;

rollback;
select 'PASS';
