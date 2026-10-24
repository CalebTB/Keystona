-- Sprint 5 projects: a user cannot write ids that belong to another user's
-- project, home, contact or document. Safe to run anywhere (BEGIN ... ROLLBACK);
-- needs two users that each own a property.
begin;

do $$
declare
  u1 uuid; u2 uuid; p1 uuid; p2 uuid;
  pr1 uuid; pr2 uuid; ph1 uuid; ph2 uuid; c1 uuid; c2 uuid; d2 uuid;
  checked int := 0;
begin
  select user_id, id into u1, p1 from properties where deleted_at is null order by created_at limit 1;
  select user_id, id into u2, p2 from properties where deleted_at is null and user_id <> u1 limit 1;
  if u2 is null then raise exception 'SKIP: needs two users with a property'; end if;

  insert into projects (property_id, user_id, name) values (p1, u1, 'T1') returning id into pr1;
  insert into projects (property_id, user_id, name) values (p2, u2, 'T2') returning id into pr2;
  insert into project_phases (project_id, user_id, name) values (pr1, u1, 'P1') returning id into ph1;
  insert into project_phases (project_id, user_id, name) values (pr2, u2, 'P2') returning id into ph2;
  insert into emergency_contacts (property_id, user_id, name, category, phone_primary)
    values (p1, u1, 'C1', 'other', '5551234567') returning id into c1;
  insert into emergency_contacts (property_id, user_id, name, category, phone_primary)
    values (p2, u2, 'C2', 'other', '5551234567') returning id into c2;
  select id into d2 from documents where user_id = u2 and deleted_at is null limit 1;

  perform set_config('request.jwt.claims', json_build_object('sub', u1)::text, true);
  set local role authenticated;

  -- legitimate writes work
  insert into project_budget_items (project_id, user_id, name, phase_id, actual_cost)
    values (pr1, u1, 'ok', ph1, 10);
  insert into project_contractors (project_id, user_id, contact_id) values (pr1, u1, c1);

  -- foreign phase
  begin
    insert into project_budget_items (project_id, user_id, name, phase_id) values (pr1, u1, 'x', ph2);
    raise exception 'FAIL: foreign phase accepted';
  exception when insufficient_privilege then checked := checked + 1; end;
  -- foreign contact
  begin
    insert into project_contractors (project_id, user_id, contact_id) values (pr1, u1, c2);
    raise exception 'FAIL: foreign contact accepted';
  exception when insufficient_privilege then checked := checked + 1; end;
  -- foreign document
  if d2 is not null then
    begin
      insert into project_documents (project_id, document_id, linked_by) values (pr1, d2, u1);
      raise exception 'FAIL: foreign document accepted';
    exception when insufficient_privilege then checked := checked + 1; end;
    begin
      insert into project_budget_items (project_id, user_id, name, receipt_document_id) values (pr1, u1, 'x', d2);
      raise exception 'FAIL: foreign receipt accepted';
    exception when insufficient_privilege then checked := checked + 1; end;
  end if;
  -- photo path outside the project folder
  begin
    insert into project_photos (project_id, user_id, storage_path) values (pr1, u1, u2::text || '/x/y/z.jpg');
    raise exception 'FAIL: foreign photo path accepted';
  exception when insufficient_privilege then checked := checked + 1; end;
  -- row owned by someone else
  begin
    insert into project_budget_items (project_id, user_id, name) values (pr1, u2, 'x');
    raise exception 'FAIL: foreign user_id accepted';
  exception when insufficient_privilege then checked := checked + 1; end;
  -- project on a property I do not own
  begin
    insert into projects (property_id, user_id, name) values (p2, u1, 'x');
    raise exception 'FAIL: foreign property accepted';
  exception when insufficient_privilege then checked := checked + 1; end;
  -- another user's project is invisible
  if exists (select 1 from projects where id = pr2) then raise exception 'FAIL: foreign project visible'; end if;

  -- soft delete and restore work with a plain UPDATE; a deleted project hides its children
  update projects set deleted_at = now() where id = pr1;
  if not found then raise exception 'FAIL: project soft delete blocked'; end if;
  if exists (select 1 from project_phases where project_id = pr1) then
    raise exception 'FAIL: deleted project children still visible';
  end if;
  update projects set deleted_at = null where id = pr1;
  if not exists (select 1 from project_phases where project_id = pr1) then
    raise exception 'FAIL: restore did not bring children back';
  end if;

  if checked < 5 then raise exception 'FAIL: only % checks ran', checked; end if;
end $$;

rollback;
select 'PASS';
