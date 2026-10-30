import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 6 Home tab, problem states (needs attention, at risk, returning),
/// in logical px at the 390 pt reference width. Read through `context.aurora`.
abstract final class AuroraHomeTabCSizes {
  // ── Overdue section ───────────────────────────────────────────────────────
  static const double labelDot = 7;
  static const double labelDotGap = 7;

  /// Gap between a section label and its card.
  static const double labelBelow = 8;
  static const double itemTile = 40;
  static const double itemTileGlyph = 20;
  static const double pillPadH = 9;
  static const double pillPadV = 4;
  static const double titleGap = 6;
  static const double rowChevron = 16;
  static const double rowPadV = 10;
  static const double rowTextGap = 2;
  static const double moreTop = 6;
  static const double moreBottom = 2;
  static const double winsIcon = 18;
  static const double chevronPillIcon = 15;
  static const double doneCheck = 22;

  /// At or above this text scale the Mark done / Snooze pair stacks.
  static const double stackButtonsScale = 1.75;

  // ── While you were away ───────────────────────────────────────────────────
  static const double awayRowGap = 6;
  static const double awayRowTile = 30;
  static const double awayTileGlyph = 16;
  static const double newKeyDot = 7;
  static const double newKeyGap = 5;
  static const double awayRowDot = 8;
  static const double awayRowDotOffset = 4;
}

abstract final class AuroraHomeTabCDurations {
  /// Stage 1 of the completion: green check, elastic.
  static const Duration check = Duration(milliseconds: 600);

  /// Stage 2: dim and strikethrough.
  static const Duration dim = Duration(milliseconds: 250);

  /// Stage 3: the item collapses.
  static const Duration collapse = Duration(milliseconds: 250);
}

abstract final class AuroraHomeTabCOpacity {
  /// Content of an item that was just checked off.
  static const double completedDim = 0.45;
}

abstract final class AuroraHomeTabCType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 10px 700 +1.2 coral-deep section label ("8 OVERDUE").
  static TextStyle get sectionLabel => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AuroraColors.coralDeep,
  );

  /// 9.5px 700 +0.6 pill ("41 DAYS OVERDUE").
  static TextStyle get pill => TextStyle(
    fontFeatures: _tabular,
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AuroraColors.coralDeep,
  );

  /// 20px 700 -0.5 title of the top overdue item.
  static TextStyle get leadTitle => const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.5,
    color: AuroraColors.ink,
  );

  /// 13px consequence line.
  static TextStyle get consequence => const TextStyle(
    fontSize: 13,
    height: 1.5,
    color: AuroraColors.inkSecondary,
  );

  /// 14px 600 compact row title.
  static TextStyle get rowTitle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );

  /// 10px 700 right label of an urgent row ("39 DAYS").
  static TextStyle get trailingUrgent => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AuroraColors.coralDeep,
  );

  static TextStyle get trailingEnded =>
      trailingUrgent.copyWith(color: AuroraColors.inkSecondary);

  static TextStyle get trailingDone =>
      trailingUrgent.copyWith(color: AuroraColors.limeDeep);

  /// 10px 600 +0.3 "+ 5 MORE OVERDUE".
  static TextStyle get more => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AuroraColors.inkSecondary,
  );

  /// 13px 1.45 quick wins sentence.
  static TextStyle get winsBody =>
      const TextStyle(fontSize: 13, height: 1.45, color: AuroraColors.ink);

  /// "Quick wins:" lead in olive.
  static TextStyle get winsLead => winsBody.copyWith(
    fontWeight: FontWeight.w700,
    color: AuroraColors.limeDeep,
  );

  /// 10px 500 +1.2 "WHILE YOU WERE AWAY" header.
  static TextStyle get awayHeader => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
    color: AuroraColors.inkSecondary,
  );

  /// 9px 700 +0.6 "NEW" key.
  static TextStyle get newKey => TextStyle(
    fontFeatures: _tabular,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AuroraColors.limeDeep,
  );
}
