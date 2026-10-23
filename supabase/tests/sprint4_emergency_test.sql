-- Sprint 4 emergency schema: columns exist and another user cannot attach rows
-- to my shutoffs. Safe to run anywhere (BEGIN ... ROLLBACK). Needs 2 profiles
-- with a property each; it creates its own rows.
begin;

do $$
declare
  u1 uuid; u2 uuid; p1 uuid; s1 uuid; l1 uuid; ok boolean;
begin
  select id into u1 from profiles order by id limit 1;
  select id into u2 from profiles where id <> u1 order by id limit 1;
  if u2 is null then raise exception 'SKIP: needs two profiles'; end if;
  select id into p1 from properties where user_id = u1 limit 1;
  if p1 is null then raise exception 'SKIP: user 1 needs a property'; end if;

  insert into utility_shutoffs (property_id, user_id, utility_type, location_description, steps)
    values (p1, u1, 'water', 'basement', '["a","b"]') returning id into s1;
  insert into shutoff_local (shutoff_id, property_id, user_id, label, location_description, handle_type)
    values (s1, p1, u1, 'Kitchen', 'under sink', 'oval') returning id into l1;

  -- act as user 2
  perform set_config('request.jwt.claims', json_build_object('sub', u2)::text, true);
  set local role authenticated;

  begin
    insert into shutoff_local (shutoff_id, property_id, user_id, label, location_description)
      values (s1, p1, u2, 'Hijack', 'x');
    raise exception 'FAIL: foreign local shutoff insert allowed';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into shutoff_photos (shutoff_id, user_id, file_path) values (s1, u2, 'x');
    raise exception 'FAIL: foreign shutoff photo insert allowed';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into shutoff_photos (shutoff_id, local_id, user_id, file_path) values (s1, l1, u2, 'x');
    raise exception 'FAIL: foreign local photo insert allowed';
  exception when insufficient_privilege or check_violation then null;
  end;

  -- owner (user 1) must not re-point own photo at a foreign shutoff
  reset role;
  declare ph uuid; s2 uuid;
  begin
    insert into shutoff_photos (shutoff_id, user_id, file_path) values (s1, u1, 'y') returning id into ph;
    perform set_config('request.jwt.claims', json_build_object('sub', u1)::text, true);
    set local role authenticated;
    begin
      update shutoff_photos set file_path = 'z' where id = ph;
      raise exception 'FAIL: non-caption column update allowed';
    exception when insufficient_privilege then null;
    end;
    update shutoff_photos set caption = 'ok' where id = ph;
    reset role;
    perform set_config('request.jwt.claims', json_build_object('sub', u2)::text, true);
    set local role authenticated;
  end;

  select count(*) = 0 into ok from shutoff_local where id = l1;
  if not ok then raise exception 'FAIL: user 2 can read user 1 local shutoff'; end if;
end $$;

rollback;
select 'PASS';
