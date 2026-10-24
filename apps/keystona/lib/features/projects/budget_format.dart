import 'package:intl/intl.dart';

import 'models/project_budget_summary.dart';

/// Money and date words for the budget screens: whole dollars on overviews,
/// cents on receipts.
abstract final class BudgetFormat {
  static final NumberFormat _whole = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _cents = NumberFormat('#,##0.00', 'en_US');
  static final DateFormat _day = DateFormat('MMM d', 'en_US');
  static final DateFormat _month = DateFormat('MMM', 'en_US');
  static final DateFormat _numeric = DateFormat('MM/dd/yyyy', 'en_US');

  /// `$8,420` (rounded to the dollar; negative gets a minus sign).
  static String money(double value) {
    final r = value.round();
    return r < 0 ? '−\$${_whole.format(-r)}' : '\$${_whole.format(r)}';
  }

  /// `$2,822.80`, with a real minus sign for negatives.
  static String money2(double value) {
    final cents = (value * 100).round();
    final text = _cents.format(cents.abs() / 100);
    return cents < 0 ? '−\$$text' : '\$$text';
  }

  /// `$4.28` without trailing noise for a unit price.
  static String unitPrice(double value) => money2(value);

  /// `1,200` / `3.5`: a quantity without a pointless `.0`.
  static String quantity(double value) =>
      value == value.roundToDouble()
          ? _whole.format(value.round())
          : value.toString();

  /// `OCT 3`.
  static String dayUpper(DateTime d) => _day.format(d).toUpperCase();

  /// `Oct 3`.
  static String day(DateTime d) => _day.format(d);

  /// `OCT`.
  static String monthUpper(DateTime d) => _month.format(d).toUpperCase();

  /// `10/05/2026`.
  static String numeric(DateTime d) => _numeric.format(d);

  /// A plain number for a text field: `4.28`, `100`.
  static String field(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : value.toString();

  /// Parses what the user typed in a money or quantity field.
  static double parse(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Share of the planned money used, 0-100 (rounded).
  static int percent(double spent, double planned) =>
      planned <= 0 ? 0 : (spent / planned * 100).round();

  /// The right-hand figure of a category row: `$4,200 / $7,000`.
  static String categoryFigure(CategoryBudgetLine c) =>
      '${money(c.spent)} / ${money(c.planned)}';
}
