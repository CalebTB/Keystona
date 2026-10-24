import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sizes for the Projects budget screens (BudgetTimeline, BudgetScale,
/// AddExpense; kit 5.9, 5.10, 5.16). Px values are logical pixels at the
/// 390 pt reference width; widgets read them through `context.aurora.of`.
abstract final class AuroraBudgetSizes {
  // ── Chart ────────────────────────────────────────────────────────────────

  /// Height of the overview chart (plot plus phase strip).
  static const double chartHeight = 196;

  /// Height of the single-category chart.
  static const double chartHeightCategory = 150;

  /// Room above the plot for the TODAY label.
  static const double chartTopInset = 14;

  /// Room under the plot for month / start labels.
  static const double chartBottomInset = 16;

  /// Height of the phase strip under the overview plot.
  static const double phaseStripHeight = 20;

  /// Narrowest a phase label cell may get before its text is clipped.
  static const double phaseCellMinWidth = 28;

  static const double spendStroke = 2.5;
  static const double planStroke = 2;
  static const double capStroke = 1.5;
  static const double todayStroke = 1.5;
  static const double gridStroke = 1;

  static const double planDash = 5;
  static const double planDashGap = 4;
  static const double capDash = 2;
  static const double capDashGap = 3;

  /// Phase strip top rule.
  static const double phaseRule = 2;

  /// Dot radii: a purchase on the line, the selected category, a line in the
  /// category chart, the largest category dot, the smallest store-trip dot.
  static const double dotSmall = 2.5;
  static const double dotSelected = 5;
  static const double dotItem = 4.5;
  static const double dotItemMax = 7;
  static const double dotTripMin = 3.5;

  /// Store-trip dots grow with the square root of the trip total divided by
  /// this (bigger trip = bigger dot).
  static const double dotTripDivisor = 3.4;

  static const double dotRing = 1.5;
  static const double dotRingItem = 2;

  /// Trips above this amount get a value tag above their dot.
  static const double tripTagMinAmount = 600;

  /// Chart plots up to this fraction above the highest value so the cap line
  /// does not sit on the edge.
  static const double yHeadroom = 1.15;

  /// Label gap from a line.
  static const double labelGap = 4;

  /// Days of lead before the first purchase and tail after today on the
  /// single-category chart.
  static const Duration categoryLead = Duration(days: 4);
  static const Duration categoryTail = Duration(days: 4);

  /// A chart always spans at least this long.
  static const Duration minSpan = Duration(days: 1);

  /// At most this many round-number grid lines on the overview plot, and the
  /// steps tried (times a power of ten).
  static const int gridMaxLines = 3;
  static const List<double> gridSteps = [1, 2, 2.5, 5, 10];

  /// A grid line closer to the budget cap than this share of a step is left
  /// out (it would sit on the cap line).
  static const double capClearance = 0.25;

  /// 1K in a grid label ("\$5K").
  static const double thousand = 1000;

  // ── Bars and rows ────────────────────────────────────────────────────────

  static const double barHeight = 6;
  static const double barHeightHero = 8;
  static const double rowMinHeight = 60;
  static const double lineRowMinHeight = 64;
  static const double rowChevron = 16;

  /// Left rule on the highlighted row.
  static const double accentRule = 3;

  static const double notePadding = 14;
  static const double noteIcon = 18;

  /// A bar never fills past its track.
  static const double barFull = 1;

  // ── Receipt ──────────────────────────────────────────────────────────────

  static const double zigzagHeight = 8;
  static const double zigzagStep = 12;
  static const double receiptDash = 3;
  static const double receiptDashGap = 3;
  static const double itemBarHeight = 4;

  /// How many items "By item" shows before "Show all".
  static const int topItems = 8;

  /// Chevron beside a trip's total.
  static const double chevron = 18;

  // ── Expense form ─────────────────────────────────────────────────────────

  static const double stepperButton = 44;
  static const double receiptThumb = 40;
  static const double receiptIcon = 20;
  static const double afterBarHeight = 6;
  static const double hatchStep = 4;
  static const double hatchStroke = 2;
}

/// Text styles for the budget screens that no shared Aurora style covers.
abstract final class AuroraBudgetType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// "$8,420" at the top of the overview and a category.
  static TextStyle get heroAmount => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -1.2,
        color: AuroraColors.ink,
      );

  /// "of $14,500" beside the hero amount.
  static TextStyle get heroOf => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkSecondary,
      );

  /// A line's name in a list.
  static TextStyle get lineName => const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// A line's money.
  static TextStyle get lineAmount => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// A category / item name in the overview list.
  static TextStyle get categoryName => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.2,
        color: AuroraColors.ink,
      );

  /// The live total in the expense form.
  static TextStyle get formTotal => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -1,
        color: AuroraColors.ink,
      );

  /// Receipt title ("MATERIALS · ITEMIZED").
  static TextStyle get receiptTitle => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 2.4,
        color: AuroraColors.ink,
      );

  /// "LEFT" amount at the foot of the receipt.
  static TextStyle get receiptLeft => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: -0.8,
        color: AuroraColors.ink,
      );

  /// Quantity stepper figure.
  static TextStyle get stepperValue => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// Value tag above a store-trip dot on the chart.
  static TextStyle get chartTag => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        height: 1.1,
        color: AuroraColors.coralDeep,
      );
}
