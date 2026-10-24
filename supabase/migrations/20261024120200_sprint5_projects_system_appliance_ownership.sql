-- Follow-up to 20261024120000: projects.system_id / appliance_id must belong
-- to the project's own property (a foreign id could link another home's item).
DROP POLICY "Users manage own projects" ON projects;
CREATE POLICY "Users manage own projects" ON projects FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (SELECT 1 FROM properties pr
                WHERE pr.id = projects.property_id AND pr.user_id = auth.uid())
    AND (system_id IS NULL OR EXISTS (
      SELECT 1 FROM systems s
      WHERE s.id = projects.system_id AND s.property_id = projects.property_id))
    AND (appliance_id IS NULL OR EXISTS (
      SELECT 1 FROM appliances a
      WHERE a.id = projects.appliance_id AND a.property_id = projects.property_id))
  );
