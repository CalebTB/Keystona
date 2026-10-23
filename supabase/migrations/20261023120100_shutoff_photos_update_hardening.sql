-- Follow-up to 20261023120000: the shutoff_photos UPDATE policy only checked
-- user_id, so an owner could re-point shutoff_id / local_id at another user's
-- shutoff. Only the caption is editable now (column grant), and the policy
-- repeats the parent-ownership checks as defence in depth.

REVOKE UPDATE ON shutoff_photos FROM PUBLIC, anon, authenticated;
GRANT UPDATE (caption) ON shutoff_photos TO authenticated;

DROP POLICY "Users can update own shutoff photos" ON shutoff_photos;
CREATE POLICY "Users can update own shutoff photos" ON shutoff_photos
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM utility_shutoffs s
      WHERE s.id = shutoff_id AND s.user_id = auth.uid()
    )
    AND (
      local_id IS NULL OR EXISTS (
        SELECT 1 FROM shutoff_local l
        WHERE l.id = local_id AND l.user_id = auth.uid()
          AND l.shutoff_id = shutoff_photos.shutoff_id
      )
    )
  );

-- Rollback: GRANT UPDATE ON shutoff_photos TO authenticated; then recreate
-- the previous policy (USING / WITH CHECK user_id = auth.uid()).
