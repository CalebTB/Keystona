-- Sprint 6 Home score: get_home_score_breakdown + get_home_health_score fix +
-- new profiles columns. Safe anywhere (BEGIN ... ROLLBACK); needs two users that
-- each own a property (one property per user). Clears the first user's property
-- contents inside the transaction so counts are deterministic; ROLLBACK restores.
begin;

do $$
declare
  u1 uuid; u2 uuid; pa uuid; cat uuid; dtype uuid;
  tA uuid; tB uuid; tC uuid; sh uuid;
  r json; h json; n int;
begin
  select user_id into u1 from properties where deleted_at is null order by created_at limit 1;
  select user_id into u2 from properties where deleted_at is null and user_id <> u1 limit 1;
  if u2 is null then raise exception 'SKIP: needs two users with a property'; end if;

  select id into pa from properties where user_id = u1 and deleted_at is null;
  delete from maintenance_tasks  where property_id = pa;
  delete from documents          where property_id = pa;
  delete from utility_shutoffs   where property_id = pa;
  delete from emergency_contacts where property_id = pa;
  delete from insurance_info     where property_id = pa;
  update properties set created_at = now() where id = pa;

  select id, category_id into dtype, cat from document_types where name = 'Deed' limit 1;
  insert into documents (property_id, user_id, name, category_id, document_type_id, file_path)
    values (pa, u1, 'Deed', cat, dtype, u1 || '/' || pa || '/t.pdf');
  insert into utility_shutoffs (property_id, user_id, utility_type, location_description)
    values (pa, u1, 'water', 'Basement, north wall') returning id into sh;
  insert into shutoff_photos (shutoff_id, user_id, file_path) values (sh, u1, u1 || '/' || pa || '/s.jpg');

  -- A: overdue (reminders on), B: overdue (reminders off), C: completed on time
  insert into maintenance_tasks (property_id, user_id, name, category, due_date, status)
    values (pa, u1, 'A', 'hvac', current_date - 5, 'scheduled') returning id into tA;
  insert into maintenance_tasks (property_id, user_id, name, category, due_date, status, notifications_enabled, notifications_off_at)
    values (pa, u1, 'B', 'hvac', current_date - 5, 'scheduled', false, now()) returning id into tB;
  insert into maintenance_tasks (property_id, user_id, name, category, due_date, status)
    values (pa, u1, 'C', 'hvac', current_date - 3, 'scheduled') returning id into tC;
  insert into task_completions (task_id, user_id, property_id, completed_date)
    values (tC, u1, pa, current_date - 4);
  update maintenance_tasks set status = 'completed' where id = tC;

  -- ownership: user B cannot read A's property
  perform set_config('request.jwt.claims', json_build_object('sub', u2)::text, true);
  set local role authenticated;
  begin
    perform get_home_score_breakdown(pa);
    raise exception 'FAIL: foreign breakdown readable';
  exception when others then
    if sqlerrm not like 'Property not found%' then raise; end if;
  end;
  begin
    perform get_home_health_score(pa);
    raise exception 'FAIL: foreign health score readable';
  exception when others then
    if sqlerrm not like 'Property not found%' then raise; end if;
  end;

  -- profiles: update own row only
  update profiles set last_app_open = now() where id = u1;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: updated a foreign profile'; end if;

  perform set_config('request.jwt.claims', json_build_object('sub', u1)::text, true);
  update profiles set last_app_open = now(), setup_guide_hidden_at = now(), reminders_reviewed_at = now() where id = u1;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: owner cannot update own new profile columns'; end if;

  -- turned-off reminders excluded from numerator and denominator
  h := get_home_health_score(pa);
  if (h->>'overdue')::int <> 1 or (h->>'total_tasks')::int <> 2 or (h->>'score')::int <> 45 then
    raise exception 'FAIL: turned-off task counted: %', h;
  end if;

  -- 30-day withholding + kit sanity (1 of 3 baseline docs => 27, 1 of 3 shutoffs => 20)
  r := get_home_score_breakdown(pa);
  if not (r->>'withheld')::boolean or (r->>'property_age_days')::int <> 1 or (r->>'trend_delta') is not null then
    raise exception 'FAIL: day-1 property not withheld: %', r;
  end if;
  if (r->>'docs')::int <> 27 then raise exception 'FAIL: docs <> 27: %', r; end if;
  if (r->>'emerg')::int <> 20 then raise exception 'FAIL: emerg <> 20: %', r; end if;
  if (r->>'maint')::int <> 45 then raise exception 'FAIL: maint <> 45: %', r; end if;
  if (r->>'composite')::int not between 34 and 35 then raise exception 'FAIL: composite: %', r; end if;

  -- age >= 30 days: not withheld, trend delta present (30 days ago docs/emerg were empty, maint 100)
  reset role;
  update properties set created_at = now() - interval '40 days' where id = pa;
  perform set_config('request.jwt.claims', json_build_object('sub', u1)::text, true);
  set local role authenticated;
  r := get_home_score_breakdown(pa);
  if (r->>'withheld')::boolean or (r->>'property_age_days')::int <> 41 then
    raise exception 'FAIL: 40-day property withheld or wrong age: %', r;
  end if;
  if (r->>'trend_delta')::int not between -16 and -15 then raise exception 'FAIL: trend_delta: %', r; end if;

  -- anon cannot execute
  reset role;
  if has_function_privilege('anon', 'public.get_home_score_breakdown(uuid)', 'execute')
     or has_function_privilege('anon', 'public.get_home_health_score(uuid)', 'execute')
     or has_function_privilege('authenticated', 'public._home_score_pillars(uuid,date)', 'execute') then
    raise exception 'FAIL: unexpected execute grant';
  end if;
  set local role anon;
  begin
    perform get_home_score_breakdown(pa);
    raise exception 'FAIL: anon executed breakdown';
  exception when insufficient_privilege then null; end;
  reset role;
end $$;

rollback;
select 'PASS';
