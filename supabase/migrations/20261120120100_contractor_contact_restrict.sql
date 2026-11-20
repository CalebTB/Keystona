-- ============================================================
-- Migration 20261120120100: keep project contractors when a contact is deleted
-- project_contractors.contact_id was ON DELETE CASCADE, so deleting an
-- emergency contact silently deleted every project contractor row for it,
-- and (through project_contractor_payments' own cascade) its payments.
-- Now the delete is refused with 23503; the app explains why.
-- ============================================================

ALTER TABLE public.project_contractors
  DROP CONSTRAINT project_contractors_contact_id_fkey,
  ADD CONSTRAINT project_contractors_contact_id_fkey
    FOREIGN KEY (contact_id) REFERENCES public.emergency_contacts(id) ON DELETE RESTRICT;

-- ============================================================
-- Rollback
-- ALTER TABLE public.project_contractors
--   DROP CONSTRAINT project_contractors_contact_id_fkey,
--   ADD CONSTRAINT project_contractors_contact_id_fkey
--     FOREIGN KEY (contact_id) REFERENCES public.emergency_contacts(id) ON DELETE CASCADE;
-- ============================================================
