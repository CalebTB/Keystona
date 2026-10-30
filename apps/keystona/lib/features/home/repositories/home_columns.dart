/// Column lists for the Home queries (never `select *`). Every name was
/// checked against information_schema on 2026-10-29.
abstract final class HomeColumns {
  static const profile =
      'display_name, last_app_open, setup_guide_hidden_at, '
      'reminders_reviewed_at';

  static const property = 'id, address_line1, year_built, created_at';

  /// Open tasks with the linked system or appliance name.
  static const openTask =
      'id, name, description, due_date, estimated_minutes, estimated_cost, '
      'diy_or_pro, tools_needed, category, systems(name), appliances(name)';

  /// Light list of every task, for the reminder count and the season card.
  static const taskLight =
      'id, season, status, due_date, notifications_enabled';

  static const completion = 'task_id, completed_date, maintenance_tasks(name)';

  static const system =
      'id, name, brand, installation_date, expected_lifespan_min, '
      'expected_lifespan_max, lifespan_override, warranty_expiration, '
      'created_at';

  static const appliance =
      'id, name, brand, purchase_date, expected_lifespan_min, '
      'expected_lifespan_max, lifespan_override, warranty_expiration, '
      'created_at';

  static const document = 'id, expiration_date';
  static const shutoff = 'utility_type, is_complete';
  static const insurance = 'carrier, expiration_date';
  static const project =
      'id, name, status, estimated_budget, actual_spent, actual_end_date, '
      'updated_at, project_phases(status, deleted_at)';
}
