-- Sprint 9 (Home History Report) 1/3: tables, RLS, private bucket, rate limits.
--
-- home_reports holds one row per published link: a home report (kind = home) or a
-- one-project page (kind = project). The snapshot is built SERVER-SIDE at publish
-- time (migration 2/3 + 3/3) and is frozen; the public link never reads live tables.
-- Writes go through SECURITY DEFINER RPCs only; the owner can SELECT their rows.
-- pdf_hash = the snapshot_hash the uploaded PDF was rendered from.
--
-- Stable error codes (SQLSTATE, message), shared by the RPCs in 3/3:
--   KL301 premium_required        KL302 stale_snapshot
--   KL303 emergency_not_linkable  P0002 not_found     22023 invalid_*

CREATE TABLE IF NOT EXISTS public.home_reports (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  property_id       uuid NOT NULL REFERENCES public.properties(id) ON DELETE CASCADE,
  kind              text NOT NULL CHECK (kind IN ('home', 'project')),
  project_id        uuid REFERENCES public.projects(id) ON DELETE CASCADE,
  code              text NOT NULL UNIQUE CHECK (code ~ '^[0-9A-HJKMNP-TV-Z]{5}$'),
  link_token        text NOT NULL UNIQUE CHECK (length(link_token) = 22),
  purpose           text CHECK (purpose IN ('sell', 'insurance', 'refi', 'me')),
  config            jsonb NOT NULL DEFAULT '{}'::jsonb,
  mode              text NOT NULL DEFAULT 'live' CHECK (mode IN ('live', 'frozen')),
  snapshot          jsonb NOT NULL,
  snapshot_hash     text NOT NULL,
  snapshot_built_at timestamptz NOT NULL DEFAULT now(),
  pdf_path          text,
  pdf_pages         smallint CHECK (pdf_pages IS NULL OR pdf_pages BETWEEN 1 AND 300),
  pdf_bytes         integer CHECK (pdf_bytes IS NULL OR pdf_bytes BETWEEN 1 AND 26214400),
  pdf_hash          text,
  expiry            text NOT NULL DEFAULT 'days30' CHECK (expiry IN ('days30', 'closing', 'never')),
  closing_date      date,
  expires_at        timestamptz,
  revoked_at        timestamptz,
  view_count        integer NOT NULL DEFAULT 0,
  last_viewed_at    timestamptz,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT home_reports_project_kind CHECK ((kind = 'project') = (project_id IS NOT NULL)),
  CONSTRAINT home_reports_closing CHECK (expiry <> 'closing' OR closing_date IS NOT NULL)
);

-- One active home report per property, one active link per project.
CREATE UNIQUE INDEX IF NOT EXISTS uq_home_reports_active_home
  ON public.home_reports (property_id) WHERE kind = 'home' AND revoked_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_home_reports_active_project
  ON public.home_reports (project_id) WHERE kind = 'project' AND revoked_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_home_reports_user ON public.home_reports (user_id);
CREATE INDEX IF NOT EXISTS idx_home_reports_property ON public.home_reports (property_id);
CREATE INDEX IF NOT EXISTS idx_home_reports_project ON public.home_reports (project_id) WHERE project_id IS NOT NULL;

ALTER TABLE public.home_reports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own reports" ON public.home_reports
  FOR SELECT USING (user_id = auth.uid());
-- No INSERT/UPDATE/DELETE policies: writes only through the SECURITY DEFINER RPCs.
REVOKE ALL ON public.home_reports FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.home_reports TO authenticated;
GRANT ALL ON public.home_reports TO service_role;

-- Rate limit counters for the public Edge Function (keyed by a salted IP hash; the
-- raw IP is never stored). RLS on, no policies: service_role only.
CREATE TABLE IF NOT EXISTS public.report_rate_limits (
  ip_hash      text NOT NULL,
  window_start timestamptz NOT NULL,
  hits         integer NOT NULL DEFAULT 0,
  PRIMARY KEY (ip_hash, window_start)
);
ALTER TABLE public.report_rate_limits ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.report_rate_limits FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.report_rate_limits TO service_role;

-- Daily-rotating salt for the IP hash, derived from a Vault secret.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM vault.secrets WHERE name = 'report_ip_salt') THEN
    PERFORM vault.create_secret(
      encode(extensions.gen_random_bytes(32), 'hex'),
      'report_ip_salt',
      'Base salt for hashing client IPs in the public report endpoint (rate limiting)'
    );
  END IF;
END $$;

-- Prune old counters hourly.
SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname = 'report-rate-limits-prune';
SELECT cron.schedule(
  'report-rate-limits-prune',
  '25 * * * *',
  $job$ DELETE FROM public.report_rate_limits WHERE window_start < now() - interval '2 hours'; $job$
);

-- Private bucket for published PDFs (and project before/after images).
-- Path scheme: {uid}/{report_id}/report.pdf (the purge job sweeps {uid}/ in every bucket).
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('reports', 'reports', false, 26214400, ARRAY['application/pdf', 'image/jpeg'])
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Users can read own reports" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'reports' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can upload own reports" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'reports' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can replace own reports" ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'reports' AND (storage.foldername(name))[1] = auth.uid()::text)
  WITH CHECK (bucket_id = 'reports' AND (storage.foldername(name))[1] = auth.uid()::text);
CREATE POLICY "Users can delete own reports" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'reports' AND (storage.foldername(name))[1] = auth.uid()::text);

-- Rollback:
--   DROP POLICY IF EXISTS "Users can read own reports" ON storage.objects;
--   DROP POLICY IF EXISTS "Users can upload own reports" ON storage.objects;
--   DROP POLICY IF EXISTS "Users can replace own reports" ON storage.objects;
--   DROP POLICY IF EXISTS "Users can delete own reports" ON storage.objects;
--   DELETE FROM storage.buckets WHERE id = 'reports';   -- after emptying it via the Storage API
--   SELECT cron.unschedule('report-rate-limits-prune');
--   DELETE FROM vault.secrets WHERE name = 'report_ip_salt';
--   DROP TABLE IF EXISTS public.report_rate_limits;
--   DROP TABLE IF EXISTS public.home_reports;
