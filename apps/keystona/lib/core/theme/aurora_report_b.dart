import 'package:flutter/material.dart';

import 'aurora_colors.dart';
import 'aurora_typography.dart';

/// Home History Report builder and project picker tokens (Sprint 9 Track A).
/// Sizes are logical pixels at the 390 pt reference width; read them through
/// `context.aurora.of(...)`.
abstract final class AuroraReportBSizes {
  // Record card ring (builder) and the Home profile card ring.
  static const double ring = 52;
  static const double ringStroke = 5;
  static const double ringCard = 48;

  // Choice cards, rows and selection marks.
  static const double rowMinHeight = 62;
  static const double radioOuter = 22;
  static const double radioDot = 10;
  static const double checkBox = 22;
  static const double checkBoxRadius = 6;
  static const double checkGlyph = 14;
  static const double selectedBorder = 2;

  // Premium pill.
  static const double pillPadH = 7;
  static const double pillPadV = 2;

  // Home profile entry card.
  static const double profileCardRadius = 18;

  // Skeleton blocks.
  static const double skelHeader = 96;
  static const double skelCard = 80;
  static const double skelRows = 280;
  static const double skelPicker = 150;

  // Preview bar: icon next to the label.
  static const double previewIcon = 20;

  /// Text scale from which the 2x2 and 3-up choice grids stack to one column.
  static const double stackTextScale = 1.6;

  /// Dashed border of the "still going" card.
  static const double dashLength = 5;
  static const double dashGap = 4;
}

abstract final class AuroraReportBType {
  static TextStyle get title => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.9,
    color: AuroraColors.ink,
  );

  static TextStyle get lead => TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AuroraColors.inkBody,
  );

  static TextStyle get ringLabel => TextStyle(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: 12,
    fontWeight: FontWeight.w800,
    color: AuroraColors.ink,
  );

  static TextStyle get ringLabelCard => TextStyle(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: 11,
    fontWeight: FontWeight.w800,
    color: AuroraColors.paper,
  );

  static TextStyle get cardTitle => TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AuroraColors.ink,
  );

  static TextStyle get cardSub => TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AuroraColors.inkSecondary,
  );

  static TextStyle get link => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AuroraColors.cobalt,
  );

  static TextStyle get chooseLink => TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: AuroraColors.cobalt,
  );

  static TextStyle get rowTitle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AuroraColors.ink,
  );

  static TextStyle get pill => TextStyle(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AuroraColors.paper,
  );

  static TextStyle get hint => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AuroraColors.inkSecondary,
  );

  static TextStyle get cost => AuroraType.h3.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get documented => AuroraType.meta.copyWith(
    color: AuroraColors.olive,
    fontWeight: FontWeight.w700,
  );
}
