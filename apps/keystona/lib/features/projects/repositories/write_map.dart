/// Turns a caller's snake_case update map into JSON-safe values: a
/// `DateTime` under a DATE column (`*_date`, `*_on`) becomes `YYYY-MM-DD`,
/// any other `DateTime` becomes ISO-8601. Null values are kept (they clear a
/// column).
Map<String, dynamic> normalizeWrite(Map<String, dynamic> data) => {
      for (final e in data.entries) e.key: _value(e.key, e.value),
    };

/// `YYYY-MM-DD` for a DATE column.
String dateOnlyString(DateTime d) => d.toIso8601String().split('T')[0];

Object? _value(String key, Object? v) {
  if (v is DateTime) {
    final isDate = key.endsWith('_date') ||
        key.endsWith('_on') ||
        key.endsWith('_until') ||
        key == 'note_date';
    return isDate ? dateOnlyString(v) : v.toUtc().toIso8601String();
  }
  return v;
}
