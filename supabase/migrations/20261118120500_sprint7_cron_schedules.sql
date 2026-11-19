-- Sprint 7: schedules (pg_cron + pg_net, secret read from Vault at run time).
--   purge-deleted-accounts  daily 03:15 UTC
--   export safety net       every 10 min: re-kick exports stuck in requested/processing
-- Both POST to the Edge Functions with header x-cron-secret.

SELECT cron.unschedule(jobname) FROM cron.job
 WHERE jobname IN ('purge-deleted-accounts-daily', 'export-user-data-retry');

SELECT cron.schedule(
  'purge-deleted-accounts-daily',
  '15 3 * * *',
  $job$
  SELECT net.http_post(
    url := 'https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/purge-deleted-accounts',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', (SELECT decrypted_secret FROM vault.decrypted_secrets WHERE name = 'internal_cron_secret')),
    body := '{}'::jsonb,
    timeout_milliseconds := 120000
  );
  $job$
);

SELECT cron.schedule(
  'export-user-data-retry',
  '*/10 * * * *',
  $job$
  SELECT net.http_post(
    url := 'https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/export-user-data',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', (SELECT decrypted_secret FROM vault.decrypted_secrets WHERE name = 'internal_cron_secret')),
    body := jsonb_build_object('request_id', r.id),
    timeout_milliseconds := 120000
  )
  FROM public.data_export_requests r
  WHERE (r.status = 'requested' AND r.requested_at < now() - interval '2 minutes')
     OR (r.status = 'processing' AND r.started_at < now() - interval '15 minutes');
  $job$
);

-- Rollback:
--   SELECT cron.unschedule('purge-deleted-accounts-daily');
--   SELECT cron.unschedule('export-user-data-retry');
