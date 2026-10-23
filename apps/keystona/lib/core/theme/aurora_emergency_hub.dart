import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Emergency Hub and shutoff screens (Sprint 4, track A) tokens. Kit px values
/// are logical px at the 390 pt reference width and are read through
/// `context.aurora` by the widgets; sizes are minimums, never fixed heights.
abstract final class AuroraEmergencyColors {
  /// Body copy on the coral Call 911 card. (white 0.88)
  static const Color onCoralBody = Color(0xE0FFFFFF);

  /// Body copy on the coral gas alert. (white 0.92)
  static const Color onCoralAlert = Color(0xEBFFFFFF);

  /// Label on the white "Call 911" button inside the gas alert.
  static const Color onCoralButton = AuroraColors.coralDeep;

  /// Body text in the coral-outline electrical warning. (ink 0.75)
  static const Color warningBody = Color(0xBF071238);
}

abstract final class AuroraEmergencyRadius {
  /// Coral gas alert card.
  static const BorderRadius alert = BorderRadius.all(Radius.circular(18));

  /// A breaker cell in the map.
  static const BorderRadius breaker = BorderRadius.all(Radius.circular(9));

  /// The number tile inside a breaker cell.
  static const BorderRadius breakerNumber =
      BorderRadius.all(Radius.circular(6));
}

abstract final class AuroraEmergencySizes {
  /// Call 911 card: minimum height, white circle and phone glyph.
  static const double callCardMin = 84;
  static const double callCircle = 52;
  static const double callGlyph = 24;

  /// Shutoff row (Hub), local shutoff row, contact/insurance row, checklist
  /// row, call card: minimum heights.
  static const double shutoffRowMin = 72;
  static const double localRowMin = 68;
  static const double contactRowMin = 64;
  static const double checklistRowMin = 64;
  static const double callRowMin = 64;

  /// Icon tile on Hub rows and the checklist; smaller tile on local rows.
  static const double tile = 40;
  static const double localTile = 36;
  static const double localTileGlyph = 18;

  /// Filled cobalt circle on a call row and its glyph; ring on list rows.
  static const double callRowCircle = 40;
  static const double callRowGlyph = 18;

  /// Numbered step circle.
  static const double stepCircle = 30;

  /// Photo tile aspect ratios (width / height).
  static const double wideAspect = 1.6;
  static const double closeupAspect = 16 / 9;
  static const double slotAspect = 4 / 3;

  /// Thickness of a progress segment on the Empty screen.
  static const double progressSegment = 6;

  /// A breaker cell: minimum height and number tile.
  static const double breakerMin = 44;
  static const double breakerNumber = 24;

  /// Number of columns in the breaker grid.
  static const int breakerColumns = 2;

  /// Placeholder rows the Hub skeleton draws per section.
  static const int skeletonShutoffs = 3;
  static const int skeletonContacts = 2;
}

abstract final class AuroraEmergencyType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 22 / 800 -0.5 - "Call 911".
  static TextStyle get callTitle => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.5,
        color: AuroraColors.paper,
      );

  /// 13 / 400 - the line under "Call 911".
  static TextStyle get callBody => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: AuroraEmergencyColors.onCoralBody,
      );

  /// 11.5 / 500 - the address line under the Hub title.
  static TextStyle get subtitle => TextStyle(
        fontFeatures: _tabular,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: AuroraColors.inkSecondary,
      );

  /// 13 / 400 - the location line on a row.
  static TextStyle get rowBody => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: AuroraColors.inkBody,
      );

  /// 13 / 600 cobalt - "Set it up · 2 min".
  static TextStyle get rowAction => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AuroraColors.cobalt,
      );

  /// 13 / 600 secondary - "All 6".
  static TextStyle get link => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkSubtle,
      );

  /// 8.5 / 700 +0.6 - the 24/7 tag. Uppercase at call site.
  static TextStyle get tiny => TextStyle(
        fontFeatures: _tabular,
        fontSize: 8.5,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.6,
        color: AuroraColors.inkSubtle,
      );

  /// 13 / 700 - initials in an avatar.
  static TextStyle get initials => TextStyle(
        fontFeatures: _tabular,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 22 / 700 -0.4 - the WHERE text, the biggest thing on a shutoff page.
  static TextStyle get where => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
        color: AuroraColors.ink,
      );

  /// 17 / 400 - a HOW step.
  static TextStyle get step => TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AuroraColors.ink,
      );

  /// 14 / 700 - the number in a step circle.
  static TextStyle get stepNumber => TextStyle(
        fontFeatures: _tabular,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 18 / 800 -0.3 - title of the gas alert.
  static TextStyle get alertTitle => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.3,
        color: AuroraColors.paper,
      );

  /// 14 / 400 - body of the gas alert.
  static TextStyle get alertBody => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AuroraEmergencyColors.onCoralAlert,
      );

  /// 13.5 / 400 - body of a notice card and of the setup note.
  static TextStyle get noticeBody => TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AuroraColors.inkBody,
      );

  /// 15 / 700 - title of a notice card, label of a call card.
  static TextStyle get noticeTitle => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// 12.5 / 600 - a breaker name.
  static TextStyle get breakerName => TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 9 / 600 - a breaker's amps.
  static TextStyle get breakerAmps => TextStyle(
        fontFeatures: _tabular,
        fontSize: 9,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkSecondary,
      );

  /// 11 / 800 - a breaker number.
  static TextStyle get breakerNumberText => TextStyle(
        fontFeatures: _tabular,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        height: 1.0,
        color: AuroraColors.ink,
      );

  /// 14 / 800 +0.5 - "MAIN" on the breaker map.
  static TextStyle get mainBreaker => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: 0.5,
        color: AuroraColors.paper,
      );

  /// 11 / 700 - "200 A · WHOLE HOUSE".
  static TextStyle get mainBreakerMeta => TextStyle(
        fontFeatures: _tabular,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.paper,
      );

  /// 9.5 / 600 +0.6 - the caption on a photo slot. Uppercase at call site.
  static TextStyle get slotLabel => TextStyle(
        fontFeatures: _tabular,
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.6,
        color: AuroraColors.inkSecondary,
      );

  /// 15 / 600 - a segmented choice.
  static TextStyle get segment => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkBody,
      );

  /// 14 / 600 - a segmented choice of three.
  static TextStyle get segmentSm => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkBody,
      );
}
