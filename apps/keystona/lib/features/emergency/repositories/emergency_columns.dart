/// Column lists for the Emergency tables (never `select *`).
abstract final class EmergencyColumns {
  static const shutoff =
      'id, property_id, user_id, utility_type, location_description, '
      'is_complete, valve_type, turn_direction, gas_company_phone, '
      'main_breaker_location, main_breaker_amperage, circuit_directory, '
      'tools_required, special_instructions, steps, company_name, '
      'company_phone, last_verified_at, created_at, updated_at';

  static const local =
      'id, shutoff_id, property_id, user_id, label, location_description, '
      'handle_type, turn_direction, notes, created_at, updated_at';

  static const photo =
      'id, shutoff_id, local_id, user_id, file_path, thumbnail_path, '
      'photo_type, caption, file_size_bytes, created_at';

  static const contact =
      'id, property_id, user_id, name, company_name, category, '
      'phone_primary, phone_secondary, email, available_hours, '
      'is_24x7, is_favorite, notes, times_used, created_at, updated_at';

  static const insurance =
      'id, property_id, user_id, policy_type, carrier, policy_number, '
      'coverage_amount, deductible, premium_annual, premium_frequency, '
      'agent_name, agent_phone, agent_email, claims_phone, effective_date, '
      'expiration_date, linked_document_id, renewal_reminder_days, '
      'wind_deductible_pct, warranty_covers, service_fee, '
      'created_at, updated_at, deleted_at';
}
