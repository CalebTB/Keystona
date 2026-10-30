import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 6 Home tab, Track A part 2: the "Do this next" card and the
/// offline "Done · will sync" button. Logical px at the 390 pt reference
/// width; read through `context.aurora`.
abstract final class AuroraHomeTabA2Sizes {
  /// Minimum height of the "1 more · ..." row at the foot of the card.
  static const double moreRowMin = 32;

  /// Gap between the card's eyebrow and the card.
  static const double eyebrowGap = 8;
}

abstract final class AuroraHomeTabA2Type {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 9.5px 700 +0.6 "6 DAYS OVERDUE" outline pill.
  static TextStyle get overduePill => TextStyle(
    fontFeatures: _tabular,
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AuroraColors.coralDeep,
  );

  /// 10px 600 +0.3 note under the card's buttons.
  static TextStyle get cardNote => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
    color: AuroraColors.inkSecondary,
  );

  /// 13px 600 "1 more · ..." row.
  static TextStyle get moreRow => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );
}
