/// Date words of the photo screens: `AUG 31`, `AUG 31 – SEP 5`, `DAY 34`.
abstract final class PhotoFormat {
  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// `AUG 31`.
  static String date(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// `Aug 31` for sentences.
  static String dateWords(DateTime d) {
    final m = _months[d.month - 1];
    return '${m[0]}${m.substring(1).toLowerCase()} ${d.day}';
  }

  /// `AUG 31 – SEP 5`; the month is not repeated inside one month
  /// (`SEP 8 – 19`).
  static String range(DateTime from, DateTime to) {
    if (from.month == to.month && from.year == to.year) {
      return from.day == to.day ? date(from) : '${date(from)} – ${to.day}';
    }
    return '${date(from)} – ${date(to)}';
  }

  /// Whole days between two dates (calendar days, never negative).
  static int daysBetween(DateTime from, DateTime to) {
    // UTC dates: local midnights are 23 h apart across a clock change.
    final d = DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
    return d < 0 ? 0 : d;
  }

  /// `DAY n` number: days since [start] plus one (at least 1).
  static int dayNumber(DateTime start, DateTime when) =>
      daysBetween(start, when) + 1;
}
