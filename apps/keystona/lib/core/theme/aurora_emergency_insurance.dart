import 'package:flutter/painting.dart';

import 'aurora_colors.dart';

/// Sprint 4 · Emergency (track C) tokens: InsuranceList and AddInsurance.
///
/// Values are logical px at the 390 pt reference width. Widgets read them
/// through `context.aurora` (`a.of(token)`), never directly as a size.
abstract final class AuroraInsurance {
  // ─── List ───────────────────────────────────────────────────────────────────

  /// Gap between the blocks of the list page (kit: 22).
  static const double blockGap = 22;

  /// Gap between policy cards (kit: 12 = `space5`).
  static const double cardGap = 12;

  /// Stat tile padding, vertical (kit: 12 x 14).
  static const double tilePadV = 12;

  /// Gap between the value and the label of a stat tile.
  static const double tileInnerGap = 3;

  /// Policy icon tile (kit: 40, radius 11).
  static const double iconTile = 40;
  static const double iconTileGlyph = 19;
  static const double iconTileRadius = 11;

  /// Policy card corner radius (kit: 18).
  static const double cardRadius = 18;

  /// Card detail row: vertical padding.
  static const double rowPadV = 6;

  /// Renewal pill padding (kit: 3 x 8).
  static const double pillPadV = 3;
  static const double pillPadH = 8;

  /// Minimum height of the Claims line / Policy PDF footer buttons.
  static const double footerMinHeight = 48;

  /// Chevron on cards and the nudge.
  static const double chevron = 16;

  /// Flood glyph in the NOT COVERED card.
  static const double gapGlyph = 20;

  /// Dash length and gap of the dashed NOT COVERED border.
  static const double dashLength = 6;
  static const double dashGap = 4;

  /// A renewal within this many days is amber ("soon").
  static const int renewalSoonDays = 30;

  /// Text scale from which the two footer buttons stack.
  static const double stackTextScale = 1.3;

  /// Skeleton block heights (mirror the stat tiles, nudge and a policy card).
  static const double skeletonTile = 64;
  static const double skeletonNudge = 74;
  static const double skeletonCard = 190;

  // ─── Form ───────────────────────────────────────────────────────────────────

  /// Gap between form blocks (kit: 20).
  static const double formGap = 20;

  /// Gap between the two fields of a row (kit: 14, `space6`).
  static const double fieldGap = 14;

  /// Scan block padding (kit: 14) and glyph size.
  static const double scanPad = 14;
  static const double scanGlyph = 22;

  /// PREMIUM tag padding.
  static const double tagPadV = 3;
  static const double tagPadH = 8;

  /// Chip rows wrap with this gap.
  static const double chipGap = 8;

  /// Reminder presets, in days (kit: 60, 30, 2 weeks).
  static const List<int> reminderDays = [60, 30, 14];

  /// Default reminder (kit: 30).
  static const int defaultReminderDays = 30;
}

/// Type styles the Insurance screens use that the shared set does not have.
abstract final class AuroraInsuranceType {
  /// 28px 800 -0.9 — page title (kit).
  static TextStyle get pageTitle => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );

  /// 20px 800 -0.5 — stat tile value.
  static TextStyle get tileValue => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.5,
        color: AuroraColors.ink,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  /// 14.5px 700 — nudge title.
  static TextStyle get nudgeTitle => const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// 13.5px 600 — card row value.
  static TextStyle get rowValue => const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AuroraColors.ink,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  /// 9px 700 +0.6 — renewal pill and PREMIUM tag.
  static TextStyle get pill => const TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.6,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  /// 13px 400 ink 65% — NOT COVERED body.
  static TextStyle get gapBody => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AuroraColors.inkBody,
      );
}
