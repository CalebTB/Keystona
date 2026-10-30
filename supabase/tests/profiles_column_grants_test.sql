-- Signed-in users cannot write billing or account-state columns of profiles.
begin;

do $$
declare
  u uuid := (select id from public.profiles limit 1);
  denied int := 0;
  col text;
begin
  perform set_config('request.jwt.claims', json_build_object('sub', u, 'role', 'authenticated')::text, true);
  set local role authenticated;

  -- allowed columns still work
  update public.profiles set display_name = display_name, last_app_open = now() where id = u;

  foreach col in array array['subscription_tier', 'trial_ends_at', 'subscription_id',
                             'trial_started_at', 'account_status',
                             'deletion_requested_at', 'deletion_scheduled_at'] loop
    begin
      if col = 'subscription_tier' then
        execute format('update public.profiles set %I = ''premium'' where id = $1', col) using u;
      elsif col = 'account_status' then
        execute format('update public.profiles set %I = %I where id = $1', col, col) using u;
      else
        execute format('update public.profiles set %I = %I where id = $1', col, col) using u;
      end if;
      raise exception 'column % was writable', col;
    exception when insufficient_privilege then
      denied := denied + 1;
    end;
  end loop;

  if denied <> 7 then raise exception 'expected 7 denials, got %', denied; end if;

  reset role;
  set local role anon;
  begin
    update public.profiles set display_name = 'x';
    raise exception 'anon could update profiles';
  exception when insufficient_privilege then null;
  end;
end $$;

rollback;
select 'PASS';
