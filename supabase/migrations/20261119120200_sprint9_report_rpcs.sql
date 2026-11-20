-- Sprint 9 (Home History Report) 3/3: publish / attach / update / revoke RPCs and the
-- service-role lookups used by the public `r` Edge Function.
--
-- Owner RPCs are SECURITY DEFINER (writes to home_reports have no RLS policy), take the
-- user from auth.uid() only, and require Premium via is_premium() (service_role-only,
-- called from inside the definer). revoke_home_report does NOT require Premium: a lapsed
-- user must always be able to turn a link off.
--
-- Stable error codes (SQLSTATE, message):
--   28000 not_authenticated   P0002 not_found (also: not the owner)   22023 invalid_*
--   KL301 premium_required    KL302 stale_snapshot    KL303 emergency_not_linkable
--
-- pdf_hash stores the snapshot_hash the uploaded PDF was rendered from.
-- On a link, purchase price is always hidden and serial numbers always masked, whatever the
-- config says; the stored config reflects that.

-- ------------------------------------------------------------------ internal helpers

CREATE OR REPLACE FUNCTION public._report_new_code()
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_alpha constant text := '0123456789ABCDEFGHJKMNPQRSTVWXYZ';  -- Crockford base32
  v_code text;
  v_bytes bytea;
  i int;
BEGIN
  LOOP
    v_bytes := extensions.gen_random_bytes(5);
    v_code := '';
    FOR i IN 0..4 LOOP
      v_code := v_code || substr(v_alpha, (get_byte(v_bytes, i) & 31) + 1, 1);
    END LOOP;
    EXIT WHEN NOT EXISTS (SELECT 1 FROM public.home_reports WHERE code = v_code);
  END LOOP;
  RETURN v_code;
END;
$$;

CREATE OR REPLACE FUNCTION public._report_new_token()
RETURNS text
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
AS $$
  -- 16 random bytes = 128 bits -> 22 url-safe characters.
  SELECT translate(rtrim(encode(extensions.gen_random_bytes(16), 'base64'), '='), '+/', '-_');
$$;

CREATE OR REPLACE FUNCTION public._report_expires_at(p_expiry text, p_closing date)
RETURNS timestamptz
LANGUAGE plpgsql
STABLE
SET search_path = ''
AS $$
BEGIN
  IF p_expiry = 'days30' THEN
    RETURN now() + interval '30 days';
  ELSIF p_expiry = 'never' THEN
    RETURN NULL;
  ELSIF p_expiry = 'closing' THEN
    IF p_closing IS NULL OR p_closing < current_date - 1 OR p_closing > current_date + 3650 THEN
      RAISE EXCEPTION 'invalid_closing_date' USING ERRCODE = '22023';
    END IF;
    RETURN (p_closing + 7)::timestamptz;   -- closing day + 7 days, UTC midnight
  END IF;
  RAISE EXCEPTION 'invalid_expiry' USING ERRCODE = '22023';
END;
$$;

CREATE OR REPLACE FUNCTION public._report_row_json(r public.home_reports)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT jsonb_build_object(
    'id', r.id, 'kind', r.kind, 'property_id', r.property_id, 'project_id', r.project_id,
    'code', r.code, 'link_token', r.link_token, 'purpose', r.purpose, 'mode', r.mode,
    'expiry', r.expiry, 'closing_date', r.closing_date, 'expires_at', r.expires_at,
    'revoked_at', r.revoked_at, 'view_count', r.view_count, 'last_viewed_at', r.last_viewed_at,
    'snapshot_hash', r.snapshot_hash, 'snapshot_built_at', r.snapshot_built_at,
    'pdf_path', r.pdf_path, 'pdf_pages', r.pdf_pages, 'pdf_bytes', r.pdf_bytes, 'pdf_hash', r.pdf_hash,
    'pdf_stale', (r.pdf_hash IS DISTINCT FROM r.snapshot_hash),
    'updated_at', r.updated_at);
$$;

-- ------------------------------------------------------------------ owner RPCs

-- Returns {id, code, link_token, snapshot, snapshot_hash, mode, expiry, expires_at,
-- pdf_hash, pdf_stale}. Same row (same link) on republish.
CREATE OR REPLACE FUNCTION public.publish_home_report(
  p_property_id uuid, p_config jsonb,
  p_mode text DEFAULT 'live', p_expiry text DEFAULT 'days30', p_closing_date date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  cfg jsonb;
  v_snap jsonb;
  v_hash text;
  v_exp timestamptz;
  r public.home_reports%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  IF NOT public.is_premium(v_uid) THEN
    RAISE EXCEPTION 'premium_required' USING ERRCODE = 'KL301';
  END IF;
  IF p_mode IS NULL OR p_mode NOT IN ('live', 'frozen') THEN
    RAISE EXCEPTION 'invalid_mode' USING ERRCODE = '22023';
  END IF;
  v_exp := public._report_expires_at(p_expiry, p_closing_date);

  PERFORM pg_advisory_xact_lock(hashtextextended('report:' || p_property_id::text, 0));

  -- A link is public: no purchase price, serials always masked, no emergency section.
  cfg := public._report_config_home(p_config);
  cfg := jsonb_set(cfg, '{privacy,hide_price}', 'true'::jsonb);
  cfg := jsonb_set(cfg, '{privacy,mask_serials}', 'true'::jsonb);
  v_snap := public._build_home_report(p_property_id, cfg, true);   -- checks ownership with auth.uid()
  v_hash := public.report_snapshot_hash(v_snap);

  SELECT * INTO r FROM public.home_reports h
   WHERE h.property_id = p_property_id AND h.kind = 'home' AND h.revoked_at IS NULL
   FOR UPDATE;
  IF FOUND THEN
    UPDATE public.home_reports h SET
      purpose = cfg ->> 'purpose', config = cfg, mode = p_mode, snapshot = v_snap,
      snapshot_hash = v_hash, snapshot_built_at = now(), expiry = p_expiry,
      closing_date = CASE WHEN p_expiry = 'closing' THEN p_closing_date END,
      expires_at = v_exp, updated_at = now()
     WHERE h.id = r.id
     RETURNING * INTO r;
  ELSE
    INSERT INTO public.home_reports
      (user_id, property_id, kind, code, link_token, purpose, config, mode, snapshot, snapshot_hash,
       expiry, closing_date, expires_at)
    VALUES
      (v_uid, p_property_id, 'home', public._report_new_code(), public._report_new_token(),
       cfg ->> 'purpose', cfg, p_mode, v_snap, v_hash, p_expiry,
       CASE WHEN p_expiry = 'closing' THEN p_closing_date END, v_exp)
    RETURNING * INTO r;
  END IF;

  RETURN public._report_row_json(r) || jsonb_build_object('snapshot', r.snapshot);
END;
$$;

-- One-project link (frozen). Same return shape as publish_home_report.
CREATE OR REPLACE FUNCTION public.publish_project_link(
  p_project_id uuid, p_config jsonb,
  p_expiry text DEFAULT 'days30', p_closing_date date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_prop uuid;
  v_snap jsonb;
  v_hash text;
  v_exp timestamptz;
  r public.home_reports%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  IF NOT public.is_premium(v_uid) THEN
    RAISE EXCEPTION 'premium_required' USING ERRCODE = 'KL301';
  END IF;
  v_exp := public._report_expires_at(p_expiry, p_closing_date);

  SELECT pj.property_id INTO v_prop FROM public.projects pj
   WHERE pj.id = p_project_id AND pj.user_id = v_uid AND pj.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtextextended('report-project:' || p_project_id::text, 0));

  v_snap := public._build_project_page(p_project_id, p_config);
  v_hash := public.report_snapshot_hash(v_snap);

  SELECT * INTO r FROM public.home_reports h
   WHERE h.project_id = p_project_id AND h.kind = 'project' AND h.revoked_at IS NULL
   FOR UPDATE;
  IF FOUND THEN
    UPDATE public.home_reports h SET
      config = v_snap -> 'config', snapshot = v_snap, snapshot_hash = v_hash, snapshot_built_at = now(),
      expiry = p_expiry, closing_date = CASE WHEN p_expiry = 'closing' THEN p_closing_date END,
      expires_at = v_exp, updated_at = now()
     WHERE h.id = r.id
     RETURNING * INTO r;
  ELSE
    INSERT INTO public.home_reports
      (user_id, property_id, kind, project_id, code, link_token, config, mode, snapshot, snapshot_hash,
       expiry, closing_date, expires_at)
    VALUES
      (v_uid, v_prop, 'project', p_project_id, public._report_new_code(), public._report_new_token(),
       v_snap -> 'config', 'frozen', v_snap, v_hash, p_expiry,
       CASE WHEN p_expiry = 'closing' THEN p_closing_date END, v_exp)
    RETURNING * INTO r;
  END IF;

  RETURN public._report_row_json(r) || jsonb_build_object('snapshot', r.snapshot);
END;
$$;

-- Binds the uploaded PDF ({uid}/{id}/report.pdf in the reports bucket) to the stored
-- snapshot. A PDF rendered from an older snapshot is rejected (KL302). Returns the row json.
CREATE OR REPLACE FUNCTION public.attach_report_pdf(
  p_id uuid, p_path text, p_pages int, p_bytes int, p_snapshot_hash text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  r public.home_reports%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  SELECT * INTO r FROM public.home_reports h
   WHERE h.id = p_id AND h.user_id = v_uid AND h.revoked_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  IF NOT public.is_premium(v_uid) THEN
    RAISE EXCEPTION 'premium_required' USING ERRCODE = 'KL301';
  END IF;
  IF p_path IS DISTINCT FROM (v_uid::text || '/' || p_id::text || '/report.pdf') THEN
    RAISE EXCEPTION 'invalid_path' USING ERRCODE = '22023';
  END IF;
  IF p_pages IS NULL OR p_pages NOT BETWEEN 1 AND 300 OR p_bytes IS NULL OR p_bytes NOT BETWEEN 1 AND 26214400 THEN
    RAISE EXCEPTION 'invalid_pdf' USING ERRCODE = '22023';
  END IF;
  IF p_snapshot_hash IS DISTINCT FROM r.snapshot_hash THEN
    RAISE EXCEPTION 'stale_snapshot' USING ERRCODE = 'KL302';
  END IF;
  UPDATE public.home_reports h SET
    pdf_path = p_path, pdf_pages = p_pages, pdf_bytes = p_bytes, pdf_hash = p_snapshot_hash,
    updated_at = now()
   WHERE h.id = r.id RETURNING * INTO r;
  RETURN public._report_row_json(r);
END;
$$;

-- Change mode and/or expiry. NULL arguments keep the current value. Returns the row json.
CREATE OR REPLACE FUNCTION public.update_report_link(
  p_id uuid, p_mode text DEFAULT NULL, p_expiry text DEFAULT NULL, p_closing_date date DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  r public.home_reports%ROWTYPE;
  v_expiry text;
  v_closing date;
  v_exp timestamptz;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  SELECT * INTO r FROM public.home_reports h
   WHERE h.id = p_id AND h.user_id = v_uid AND h.revoked_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  IF NOT public.is_premium(v_uid) THEN
    RAISE EXCEPTION 'premium_required' USING ERRCODE = 'KL301';
  END IF;
  IF p_mode IS NOT NULL AND (p_mode NOT IN ('live', 'frozen') OR (r.kind = 'project' AND p_mode = 'live')) THEN
    RAISE EXCEPTION 'invalid_mode' USING ERRCODE = '22023';
  END IF;

  v_expiry := coalesce(p_expiry, r.expiry);
  v_closing := CASE WHEN v_expiry = 'closing' THEN coalesce(p_closing_date, r.closing_date) END;
  v_exp := CASE WHEN p_expiry IS NULL AND p_closing_date IS NULL THEN r.expires_at
                ELSE public._report_expires_at(v_expiry, v_closing) END;

  UPDATE public.home_reports h SET
    mode = coalesce(p_mode, h.mode), expiry = v_expiry, closing_date = v_closing,
    expires_at = v_exp, updated_at = now()
   WHERE h.id = r.id RETURNING * INTO r;
  RETURN public._report_row_json(r);
END;
$$;

-- "Turn off". Idempotent. Not Premium-gated on purpose. Re-sharing makes a NEW token.
CREATE OR REPLACE FUNCTION public.revoke_home_report(p_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.home_reports h WHERE h.id = p_id AND h.user_id = v_uid) THEN
    RAISE EXCEPTION 'not_found' USING ERRCODE = 'P0002';
  END IF;
  UPDATE public.home_reports h SET revoked_at = now(), updated_at = now()
   WHERE h.id = p_id AND h.user_id = v_uid AND h.revoked_at IS NULL;
  RETURN true;
END;
$$;

-- ------------------------------------------------------------------ service-role lookups

-- By secret link token. NULL = unknown token. Revoked, expired, deactivated or
-- pending-deletion owners, and deleted properties all return only {status:'gone'}.
-- Active: {status:'active', id, code, kind, pdf_path, pdf_pages, file_name}.
-- Active but no PDF uploaded yet: {status:'not_ready'}.
CREATE OR REPLACE FUNCTION public.report_for_link(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  r public.home_reports%ROWTYPE;
  v_ok boolean;
  v_street text;
  v_city text;
BEGIN
  IF p_token IS NULL OR length(p_token) <> 22 THEN
    RETURN NULL;
  END IF;
  SELECT * INTO r FROM public.home_reports h WHERE h.link_token = p_token;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;
  SELECT (pf.account_status::text = 'active' AND pr.deleted_at IS NULL), pr.address_line1, pr.city
    INTO v_ok, v_street, v_city
    FROM public.properties pr
    JOIN public.profiles pf ON pf.id = pr.user_id
   WHERE pr.id = r.property_id;
  IF NOT coalesce(v_ok, false) THEN
    RETURN jsonb_build_object('status', 'gone', 'reason', 'unavailable');
  END IF;
  IF r.revoked_at IS NOT NULL THEN
    RETURN jsonb_build_object('status', 'gone', 'reason', 'revoked');
  END IF;
  IF r.expires_at IS NOT NULL AND r.expires_at <= now() THEN
    RETURN jsonb_build_object('status', 'gone', 'reason', 'expired');
  END IF;
  IF r.pdf_path IS NULL THEN
    RETURN jsonb_build_object('status', 'not_ready');
  END IF;
  RETURN jsonb_build_object(
    'status', 'active', 'id', r.id, 'code', r.code, 'kind', r.kind,
    'pdf_path', r.pdf_path, 'pdf_pages', r.pdf_pages,
    'file_name', CASE WHEN r.kind = 'home'
                      THEN coalesce(nullif(trim(both '-' from regexp_replace(coalesce(v_street, ''), '[^A-Za-z0-9]+', '-', 'g')), ''), 'Home')
                           || '-Home-History.pdf'
                      ELSE coalesce(nullif(trim(both '-' from regexp_replace(coalesce(v_city, ''), '[^A-Za-z0-9]+', '-', 'g')), ''), 'Home')
                           || '-Project.pdf' END);
END;
$$;

-- By public report code (verification). Accepts "KS-7HX2Q", "7hx2q" (Crockford: I,L->1, O->0).
-- NULL = unknown or owner unavailable. Active: {code,status:'active',issued_on,pages,city,state}
-- (city only, never the street). Revoked/expired: {code,status:'turned_off'|'expired',issued_on}.
CREATE OR REPLACE FUNCTION public.report_for_code(p_code text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_code text;
  r public.home_reports%ROWTYPE;
  v_ok boolean;
  v_city text;
  v_state text;
BEGIN
  v_code := upper(btrim(coalesce(p_code, '')));
  v_code := regexp_replace(v_code, '^KS-?', '');
  v_code := translate(v_code, 'ILO', '110');
  IF v_code !~ '^[0-9A-HJKMNP-TV-Z]{5}$' THEN
    RETURN NULL;
  END IF;
  SELECT * INTO r FROM public.home_reports h WHERE h.code = v_code;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;
  SELECT (pf.account_status::text = 'active' AND pr.deleted_at IS NULL), pr.city, pr.state
    INTO v_ok, v_city, v_state
    FROM public.properties pr
    JOIN public.profiles pf ON pf.id = pr.user_id
   WHERE pr.id = r.property_id;
  IF NOT coalesce(v_ok, false) THEN
    RETURN NULL;
  END IF;
  IF r.revoked_at IS NOT NULL THEN
    RETURN jsonb_build_object('code', r.code, 'status', 'turned_off', 'issued_on', r.created_at::date);
  END IF;
  IF r.expires_at IS NOT NULL AND r.expires_at <= now() THEN
    RETURN jsonb_build_object('code', r.code, 'status', 'expired', 'issued_on', r.created_at::date);
  END IF;
  RETURN jsonb_build_object('code', r.code, 'status', 'active', 'issued_on', r.created_at::date,
                            'pages', r.pdf_pages, 'city', v_city, 'state', v_state);
END;
$$;

-- Counts a view of an active link. No IP, city or user agent is stored.
CREATE OR REPLACE FUNCTION public.record_report_view(p_id uuid)
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
AS $$
  UPDATE public.home_reports h
     SET view_count = h.view_count + 1, last_viewed_at = now()
   WHERE h.id = p_id AND h.revoked_at IS NULL AND (h.expires_at IS NULL OR h.expires_at > now());
$$;

-- Per-minute counter per salted IP hash. TRUE = allowed.
CREATE OR REPLACE FUNCTION public.report_rate_hit(p_ip_hash text, p_limit int DEFAULT 60)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
AS $$
  INSERT INTO public.report_rate_limits AS l (ip_hash, window_start, hits)
  VALUES (p_ip_hash, date_trunc('minute', now()), 1)
  ON CONFLICT (ip_hash, window_start) DO UPDATE SET hits = l.hits + 1
  RETURNING l.hits <= p_limit;
$$;

-- Salt for hashing IPs: derived from the Vault secret and rotated daily.
CREATE OR REPLACE FUNCTION public.report_ip_salt()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT encode(extensions.digest(
           convert_to(s.decrypted_secret || ':' || current_date::text, 'UTF8'), 'sha256'), 'hex')
    FROM vault.decrypted_secrets s WHERE s.name = 'report_ip_salt';
$$;

-- ------------------------------------------------------------------ grants

DO $$
DECLARE f text;
BEGIN
  -- Owner RPCs: authenticated + service_role.
  FOREACH f IN ARRAY ARRAY[
    'publish_home_report(uuid, jsonb, text, text, date)',
    'publish_project_link(uuid, jsonb, text, date)',
    'attach_report_pdf(uuid, text, int, int, text)',
    'update_report_link(uuid, text, text, date)',
    'revoke_home_report(uuid)']
  LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO authenticated, service_role', f);
  END LOOP;
  -- Edge Function only.
  FOREACH f IN ARRAY ARRAY[
    'report_for_link(text)', 'report_for_code(text)', 'record_report_view(uuid)',
    'report_rate_hit(text, int)', 'report_ip_salt()']
  LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
  -- Internal helpers: callable only from the definers above.
  FOREACH f IN ARRAY ARRAY[
    '_report_new_code()', '_report_new_token()', '_report_expires_at(text, date)',
    '_report_row_json(public.home_reports)']
  LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
  END LOOP;
END $$;

-- Rollback:
--   DROP FUNCTION IF EXISTS public.report_ip_salt(), public.report_rate_hit(text, int),
--     public.record_report_view(uuid), public.report_for_code(text), public.report_for_link(text),
--     public.revoke_home_report(uuid), public.update_report_link(uuid, text, text, date),
--     public.attach_report_pdf(uuid, text, int, int, text), public.publish_project_link(uuid, jsonb, text, date),
--     public.publish_home_report(uuid, jsonb, text, text, date), public._report_row_json(public.home_reports),
--     public._report_expires_at(text, date), public._report_new_token(), public._report_new_code();
