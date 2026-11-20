-- ============================================================
-- Migration 20261120120200: copy the sign-up name into profiles
-- handle_new_user inserted only (id, email). The name typed at sign-up (or
-- given by Apple/Google) stayed in auth metadata, while Home reads
-- profiles.display_name. The client's upsert after sign-up hit the column
-- grants (no UPDATE on profiles.id) and is removed in the app.
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
BEGIN
  INSERT INTO public.profiles (id, email, display_name)
  VALUES (
    NEW.id,
    NEW.email,
    nullif(trim(coalesce(
      NEW.raw_user_meta_data ->> 'display_name',
      NEW.raw_user_meta_data ->> 'full_name',
      NEW.raw_user_meta_data ->> 'name'
    )), '')
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$function$;

-- Backfill accounts created before this fix.
UPDATE public.profiles p
SET display_name = nullif(trim(coalesce(
      u.raw_user_meta_data ->> 'display_name',
      u.raw_user_meta_data ->> 'full_name',
      u.raw_user_meta_data ->> 'name')), '')
FROM auth.users u
WHERE u.id = p.id AND p.display_name IS NULL;

-- ============================================================
-- Rollback: restore the previous body
-- CREATE OR REPLACE FUNCTION public.handle_new_user() RETURNS trigger
-- LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public' AS $f$
-- BEGIN
--   INSERT INTO public.profiles (id, email) VALUES (NEW.id, NEW.email)
--   ON CONFLICT (id) DO NOTHING;
--   RETURN NEW;
-- END; $f$;
-- (the backfilled names are kept)
-- ============================================================
