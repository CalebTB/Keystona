/// Calendar seasons (northern hemisphere, by month), matching the
/// `maintenance_tasks.season` values.
abstract final class HomeSeason {
  static const List<String> names = ['winter', 'spring', 'summer', 'fall'];

  /// 'spring' for March to May, and so on.
  static String of(DateTime d) {
    final m = d.month;
    if (m >= DateTime.march && m <= DateTime.may) return 'spring';
    if (m >= DateTime.june && m <= DateTime.august) return 'summer';
    if (m >= DateTime.september && m <= DateTime.november) return 'fall';
    return 'winter';
  }

  /// Last calendar day of the season that [d] is in.
  static DateTime endOf(DateTime d) {
    final lastMonth = switch (of(d)) {
      'spring' => DateTime.may,
      'summer' => DateTime.august,
      'fall' => DateTime.november,
      _ => DateTime.february,
    };
    var year = d.year;
    if (lastMonth == DateTime.february && d.month >= DateTime.december) {
      year += 1;
    }
    return DateTime(year, lastMonth + 1, 0);
  }

  /// "Fall".
  static String title(String season) =>
      '${season[0].toUpperCase()}${season.substring(1)}';

  /// Insight detail line for a season's prep checklist.
  static String prepDetail(String season) => switch (season) {
    'fall' => 'Winterize before the first freeze',
    'winter' => 'Keep the cold out and the pipes safe',
    'spring' => 'Check for winter damage',
    _ => 'Get ready for the heat',
  };
}
