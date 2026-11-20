-- ============================================================
-- Migration 20261120120000: completion-photos bucket
-- Task completion photos upload to `completion-photos` at
-- {uid}/{property}/{completion}/{file} (supabase_task_detail_repository.dart),
-- but the bucket was never created, so every upload failed.
-- ============================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('completion-photos', 'completion-photos', false, 15728640,
        ARRAY['image/jpeg', 'image/png', 'image/heic', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Users can view own completion photos"
  ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'completion-photos' AND (storage.foldername(name))[1] = (auth.uid())::text);

CREATE POLICY "Users can upload own completion photos"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'completion-photos' AND (storage.foldername(name))[1] = (auth.uid())::text);

CREATE POLICY "Users can update own completion photos"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'completion-photos' AND (storage.foldername(name))[1] = (auth.uid())::text);

CREATE POLICY "Users can delete own completion photos"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'completion-photos' AND (storage.foldername(name))[1] = (auth.uid())::text);

-- ============================================================
-- Rollback
-- DROP POLICY IF EXISTS "Users can view own completion photos" ON storage.objects;
-- DROP POLICY IF EXISTS "Users can upload own completion photos" ON storage.objects;
-- DROP POLICY IF EXISTS "Users can update own completion photos" ON storage.objects;
-- DROP POLICY IF EXISTS "Users can delete own completion photos" ON storage.objects;
-- DELETE FROM storage.buckets WHERE id = 'completion-photos';  -- only when empty
-- ============================================================
