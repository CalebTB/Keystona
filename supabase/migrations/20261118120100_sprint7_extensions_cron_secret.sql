-- Sprint 7: pg_cron + pg_net, and the shared internal secret.
--
-- One random secret lives in Vault ('internal_cron_secret'). Cron jobs and the
-- request_data_export RPC send it as header x-cron-secret to the purge/export
-- Edge Functions, which verify it through internal_cron_secret_ok() (service_role
-- only), so no Edge Function env value has to be copied by hand.

CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_cron;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM vault.secrets WHERE name = 'internal_cron_secret') THEN
    PERFORM vault.create_secret(
      encode(extensions.gen_random_bytes(32), 'hex'),
      'internal_cron_secret',
      'Shared secret for cron/pg_net calls to purge-deleted-accounts and export-user-data (header x-cron-secret)'
    );
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.internal_cron_secret_ok(p_secret text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT p_secret IS NOT NULL AND p_secret <> ''
     AND EXISTS (
       SELECT 1 FROM vault.decrypted_secrets
       WHERE name = 'internal_cron_secret' AND decrypted_secret = p_secret
     );
$$;
REVOKE ALL ON FUNCTION public.internal_cron_secret_ok(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.internal_cron_secret_ok(text) TO service_role;

-- Rollback:
--   DROP FUNCTION IF EXISTS public.internal_cron_secret_ok(text);
--   DELETE FROM vault.secrets WHERE name = 'internal_cron_secret';
--   DROP EXTENSION IF EXISTS pg_cron; DROP EXTENSION IF EXISTS pg_net;
