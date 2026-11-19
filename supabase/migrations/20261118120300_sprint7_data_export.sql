-- Sprint 7: data export requests, request_data_export() RPC, private exports bucket.
--
-- Trigger mechanism: the RPC inserts the row and immediately POSTs
-- {request_id} to the export-user-data Edge Function through pg_net (header
-- x-cron-secret from Vault). A pg_cron safety net (see the schedule migration)
-- re-kicks requests stuck in requested/processing.
--
-- Stable error codes (SQLSTATE, message):
--   KL201 export_already_open   an export is still being prepared
--   KL202 export_rate_limited   one export per 24 hours

CREATE TABLE IF NOT EXISTS public.data_export_requests (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  kind         text NOT NULL DEFAULT 'full' CHECK (kind IN ('full', 'documents')),
  status       text NOT NULL DEFAULT 'requested'
               CHECK (status IN ('requested', 'processing', 'ready', 'sent', 'failed')),
  requested_at timestamptz NOT NULL DEFAULT now(),
  started_at   timestamptz,
  completed_at timestamptz,
  expires_at   timestamptz,
  file_path    text,          -- exports bucket path of the link page: {uid}/{id}/index.html
  email_sent   boolean NOT NULL DEFAULT false,
  error_code   text,
  attempts     smallint NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_data_export_requests_user ON public.data_export_requests (user_id, requested_at DESC);

ALTER TABLE public.data_export_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own export requests" ON public.data_export_requests
  FOR SELECT USING (user_id = auth.uid());
-- No INSERT/UPDATE/DELETE policies: writes only through the RPC / service_role.
REVOKE ALL ON public.data_export_requests FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.data_export_requests TO authenticated;
GRANT ALL ON public.data_export_requests TO service_role;

CREATE OR REPLACE FUNCTION public.request_data_export(kind text DEFAULT 'full')
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_id uuid;
  v_requested timestamptz;
  v_secret text;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  IF kind NOT IN ('full', 'documents') THEN
    RAISE EXCEPTION 'invalid_export_kind' USING ERRCODE = '22023';
  END IF;

  -- Serialise concurrent calls from the same user.
  PERFORM pg_advisory_xact_lock(hashtextextended('export:' || v_uid::text, 0));

  IF EXISTS (SELECT 1 FROM public.data_export_requests r
              WHERE r.user_id = v_uid AND r.status IN ('requested', 'processing')) THEN
    RAISE EXCEPTION 'export_already_open' USING ERRCODE = 'KL201';
  END IF;
  IF EXISTS (SELECT 1 FROM public.data_export_requests r
              WHERE r.user_id = v_uid AND r.requested_at > now() - interval '24 hours') THEN
    RAISE EXCEPTION 'export_rate_limited' USING ERRCODE = 'KL202',
      HINT = 'One export per 24 hours';
  END IF;

  INSERT INTO public.data_export_requests (user_id, kind)
  VALUES (v_uid, kind)
  RETURNING id, requested_at INTO v_id, v_requested;

  -- Kick the Edge Function now; failures must never block the request (the cron safety net retries).
  BEGIN
    SELECT decrypted_secret INTO v_secret FROM vault.decrypted_secrets WHERE name = 'internal_cron_secret';
    IF v_secret IS NOT NULL THEN
      PERFORM net.http_post(
        url := 'https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/export-user-data',
        headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-secret', v_secret),
        body := jsonb_build_object('request_id', v_id)
      );
    END IF;
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;

  RETURN jsonb_build_object('id', v_id, 'status', 'requested', 'kind', kind, 'requested_at', v_requested);
END;
$$;
REVOKE ALL ON FUNCTION public.request_data_export(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_data_export(text) TO authenticated, service_role;

-- Private bucket: owner can read {uid}/..., nobody but service_role writes.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('exports', 'exports', false, 52428800,
        ARRAY['application/json', 'text/csv', 'text/html', 'text/plain'])
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Users can read own exports" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'exports' AND (storage.foldername(name))[1] = auth.uid()::text);

-- Rollback:
--   DROP POLICY IF EXISTS "Users can read own exports" ON storage.objects;
--   DELETE FROM storage.buckets WHERE id = 'exports';   -- after emptying it via the Storage API
--   DROP FUNCTION IF EXISTS public.request_data_export(text);
--   DROP TABLE IF EXISTS public.data_export_requests;
