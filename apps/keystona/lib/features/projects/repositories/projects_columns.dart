/// Column lists for the Projects tables (never `select *`).
abstract final class ProjectsColumns {
  static const project =
      'id, property_id, user_id, name, description, project_type, '
      'project_kind, status, work_type, system_id, appliance_id, '
      'next_time_notes, estimated_budget, actual_spent, planned_start_date, '
      'planned_end_date, actual_start_date, actual_end_date, '
      'cover_photo_path, phase_count, contractor_ids, created_at, '
      'updated_at, deleted_at';

  static const phase =
      'id, project_id, user_id, name, description, status, sort_order, '
      'planned_start_date, planned_end_date, actual_start_date, '
      'actual_end_date, planned_budget, created_at, updated_at, deleted_at';

  static const budgetItem =
      'id, project_id, user_id, name, category, estimated_cost, actual_cost, '
      'is_paid, vendor, receipt_document_id, phase_id, notes, purchased_on, '
      'quantity, unit, unit_price, is_return, is_fee, item_key, trip_id, '
      'created_at, updated_at, deleted_at';

  static const budgetCategory =
      'id, project_id, user_id, category, planned_amount, created_at, '
      'updated_at';

  static const trip =
      'id, project_id, user_id, vendor, purchased_on, receipt_document_id, '
      'created_at, updated_at';

  static const contractor =
      'id, project_id, contact_id, user_id, role, contract_amount, '
      'amount_paid, rating, review_notes, phase_id, site_days, site_hours, '
      'site_notes, insurance_expires_on, license_checked_on, found_via, '
      'linked_document_id, created_at';

  static const contractorWithContact =
      '$contractor, emergency_contacts(name, company_name, phone_primary, email)';

  static const payment =
      'id, project_id, project_contractor_id, user_id, label, amount, '
      'due_on, paid_on, method, receipt_document_id, created_at, updated_at';

  static const photo =
      'id, project_id, storage_path, thumbnail_path, photo_type, room_tag, '
      'phase_id, pair_id, caption, taken_at, note_id, created_at';

  static const pair =
      'id, project_id, user_id, before_photo_id, after_photo_id, name, '
      'created_at, updated_at';

  static const note =
      'id, project_id, phase_id, user_id, title, content, note_date, '
      'note_kind, is_pinned, follow_up_done_at, contact_id, document_id, '
      'created_at, updated_at, deleted_at';

  static const documentLink =
      'id, project_id, document_id, link_type, linked_by, contact_id, '
      'created_at, documents!inner(name, created_at, document_types(name))';

  static const step =
      'id, project_id, phase_id, user_id, title, kind, due_date, done_at, '
      'contact_id, snoozed_until, created_at, updated_at';
}
