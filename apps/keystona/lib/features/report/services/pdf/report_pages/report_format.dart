/// Pure text formatting for the report PDF (and the Preview subtitle).
abstract final class ReportFormat {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// `9070` -> `$9,070`; null -> null.
  static String? money(double? v) {
    if (v == null) return null;
    final whole = v.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    return '${v < 0 ? '-' : ''}\$$buf';
  }

  /// `Oct 5, 2026`.
  static String dayLabel(DateTime d) =>
      '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// `Jun 2026`.
  static String monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  /// `2,140`.
  static String grouped(int n) => money(n.toDouble())!.substring(1);

  /// `1.2 MB`, `340 KB`.
  static String fileSize(int bytes) {
    const kb = 1024;
    const mb = kb * 1024;
    if (bytes >= mb) return '${(bytes / mb).toStringAsFixed(1)} MB';
    return '${(bytes / kb).ceil()} KB';
  }

  /// The built-in PDF font covers Latin-1 only. Map the few typographic
  /// characters the copy uses to plain equivalents so nothing prints as "?".
  static String safe(String s) => s
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('…', '...')
      .replaceAll('•', '*')
      .replaceAll(' ', ' ');

  /// `1428 Elm Hollow Ln` -> `1428-Elm-Hollow-Ln-Home-History.pdf`-style stem.
  static String fileStem(String? street) {
    final cleaned = (street ?? 'Home')
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return cleaned.isEmpty ? 'Home' : cleaned;
  }

  static String fileName(String? street) =>
      '${fileStem(street)}-Home-History.pdf';

  /// `Springfield, AL 35758 · built 1998 · 2,140 sq ft · 4 bed / 2.5 bath`.
  static String propertyLine({
    String? city,
    String? state,
    String? zip,
    int? yearBuilt,
    int? squareFeet,
    int? bedrooms,
    double? bathrooms,
    int? climateZone,
  }) {
    final place = [
      [city, state].whereType<String>().where((e) => e.isNotEmpty).join(', '),
      ?zip,
    ].where((e) => e.isNotEmpty).join(' ');
    final bath = bathrooms == null
        ? null
        : (bathrooms == bathrooms.roundToDouble()
              ? bathrooms.toInt().toString()
              : bathrooms.toString());
    final parts = <String>[
      if (place.isNotEmpty) place,
      if (yearBuilt != null) 'built $yearBuilt',
      if (squareFeet != null) '${grouped(squareFeet)} sq ft',
      if (bedrooms != null || bath != null)
        [
          if (bedrooms != null) '$bedrooms bed',
          if (bath != null) '$bath bath',
        ].join(' / '),
      if (climateZone != null) 'climate $climateZone',
    ];
    return parts.join(' · ');
  }
}
