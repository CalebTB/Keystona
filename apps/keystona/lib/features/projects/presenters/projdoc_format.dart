import 'package:intl/intl.dart';

/// Pure display formats shared by the contractor, document and note screens.
abstract final class ProjdocFormat {
  static final NumberFormat _whole =
      NumberFormat.currency(symbol: r'$', decimalDigits: 0);
  static final NumberFormat _cents =
      NumberFormat.currency(symbol: r'$', decimalDigits: 2);

  /// `$1,400` (cents shown only when the amount has them).
  static String money(double value) {
    final cents = (value * 100).round();
    return cents % 100 == 0 ? _whole.format(value) : _cents.format(value);
  }

  /// `OCT 4`.
  static String shortDate(DateTime date) =>
      DateFormat('MMM d').format(date).toUpperCase();

  /// `MAR 2027`.
  static String monthYear(DateTime date) =>
      DateFormat('MMM yyyy').format(date).toUpperCase();

  /// `SEP 28 – OCT 23`, one date when only one is known, else null.
  static String? range(DateTime? start, DateTime? end) {
    if (start == null && end == null) return null;
    if (start == null || end == null) return shortDate((start ?? end)!);
    return '${shortDate(start)} – ${shortDate(end)}';
  }

  /// Calendar day without a time, so day maths ignores the clock.
  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// `Mar 3, 2027` for a field value.
  static String fieldDate(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date);

  /// Reads an amount typed with `$` and thousands separators; null when it
  /// holds no number.
  static double? parseMoney(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
    return cleaned.isEmpty ? null : double.tryParse(cleaned);
  }

  /// Text for an amount field: empty when null, no trailing `.0`.
  static String moneyField(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }
}
