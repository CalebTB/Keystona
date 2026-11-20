/// Tolerant readers for the builder JSON: a missing or odd value becomes null
/// (or the fallback) instead of throwing, so an older or newer snapshot
/// version still opens.
abstract final class ReportJson {
  static Map<String, dynamic>? map(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : null;

  static List<Map<String, dynamic>> maps(Object? v) => [
    if (v is List)
      for (final e in v)
        if (e is Map) Map<String, dynamic>.from(e),
  ];

  static List<String> strings(Object? v) => [
    if (v is List)
      for (final e in v)
        if (e != null) '$e',
  ];

  static String? str(Object? v) {
    if (v == null) return null;
    final s = '$v';
    return s.isEmpty ? null : s;
  }

  static int? integer(Object? v) => v is num ? v.toInt() : int.tryParse('$v');

  static double? number(Object? v) =>
      v is num ? v.toDouble() : double.tryParse('$v');

  static bool flag(Object? v, {bool fallback = false}) =>
      v is bool ? v : fallback;

  /// `YYYY-MM-DD` or a full timestamp.
  static DateTime? date(Object? v) =>
      v == null ? null : DateTime.tryParse('$v');
}
