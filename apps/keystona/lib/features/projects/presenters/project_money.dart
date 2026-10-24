/// Dollar and date wording shared by the Projects shell screens.
abstract final class ProjectMoney {
  /// `$1,100`; whole dollars (cents only matter on the receipt screens).
  static String whole(double value) {
    final cents = (value * 100).round();
    final negative = cents < 0;
    final dollars = (cents.abs() / 100).round();
    final digits = dollars.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '${negative ? '-' : ''}\$$buffer';
  }

  /// `May 24, 2026`.
  static String fullDate(DateTime d) =>
      '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// `Oct 31`.
  static String shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// `Apr 2027`.
  static String monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Parses what a person types in a dollar field (`$6,500`, `6500.5`).
  /// Null for empty; [double.nan] is never returned: bad input is null too,
  /// check [isValidAmount] first.
  static double? parse(String text) {
    final cleaned = text.replaceAll(RegExp(r'[\s$,]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// True for empty text or a non-negative number.
  static bool isValidAmount(String text) {
    final cleaned = text.replaceAll(RegExp(r'[\s$,]'), '');
    if (cleaned.isEmpty) return true;
    final v = double.tryParse(cleaned);
    return v != null && v >= 0 && v.isFinite;
  }
}
