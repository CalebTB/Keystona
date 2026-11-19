import 'package:flutter/painting.dart';

import 'aurora_colors.dart';

/// Settings Hub, Profile and Help tokens (Track A). Kit px values are logical
/// px at the 390 pt reference width; widgets read them through `context.aurora`.
abstract final class AuroraSettingsBSizes {
  /// Hub row: outlined icon tile, its glyph, and the row's minimum height.
  static const double rowTile = 32;
  static const double rowGlyph = 17;
  static const double rowMinHeight = 56;

  /// Chevron at the right edge of a row.
  static const double chevron = 16;

  /// Cobalt initial avatar on the Hub account card.
  static const double hubAvatar = 52;

  /// Search field on Help.
  static const double searchHeight = 46;

  /// Minimum height of a Help accordion header.
  static const double faqMinHeight = 56;

  /// Min height of a Help topic tile.
  static const double topicMinHeight = 60;

  /// Text link rows (Terms, Privacy, What's new).
  static const double linkMinHeight = 36;

  /// Strength bar segments on the password field.
  static const double strengthSegment = 4;

  /// Mail glyph inside the contact circle.
  static const double contactGlyph = 18;

  /// Padding of the small mono pills (30 DAYS FREE, THIS DEVICE, PREMIUM).
  static const double pillV = 2;
  static const double pillH = 7;

  /// Dash and gap of the locked email field's dashed border.
  static const double dash = 4;
  static const double dashGap = 3;

  /// Lock glyph on the PREMIUM pill and the locked email field.
  static const double lockGlyph = 12;
}

/// Colors used only by these screens.
abstract final class AuroraSettingsBColors {
  /// Chevron and meta text on the ink account card (white 50%).
  static const Color onInkMuted = Color(0x80FFFFFF);

  /// Dashed border of the locked email field (ink 18%).
  static const Color lockedBorder = Color(0x2E071238);
}

/// Behavior numbers for the Help search and the password rule.
abstract final class AuroraSettingsBRules {
  /// Minimum length of a new password.
  static const int passwordMin = 8;

  /// Strength scale 0..4 (segments in the bar).
  static const int strengthMax = 4;

  /// Name field limit.
  static const int nameMax = 60;

  /// A KB/MB/GB step.
  static const int byteStep = 1024;
}

/// Type styles the kit draws on these screens that the shared scale lacks.
abstract final class AuroraSettingsBType {
  /// 28/800 -0.9: pushed-screen title ("Profile", "Help").
  static TextStyle get screenTitle => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );

  /// 15/600: row title and FAQ question.
  static TextStyle get rowTitle => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AuroraColors.ink,
      );

  /// 13/400 ink 55%: row value, right-aligned.
  static TextStyle get rowValue => const TextStyle(
        fontSize: 13,
        height: 1.3,
        color: AuroraColors.inkSecondary,
      );

  /// 18/700: name on the account card, headline on the Premium card.
  static TextStyle get cardTitle => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.3,
        color: AuroraColors.ink,
      );

  /// 13.5/400: paragraph on the Premium card.
  static TextStyle get cardBody => const TextStyle(
        fontSize: 13.5,
        height: 1.45,
        color: AuroraColors.inkBody,
      );

  /// 14/400 ink 70%: FAQ answer.
  static TextStyle get answer => const TextStyle(
        fontSize: 14,
        height: 1.5,
        color: AuroraColors.inkBody,
      );

  /// 13/600 ink 60%: footer links (Terms, Privacy, What's new).
  static TextStyle get link => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AuroraColors.inkSubtle,
      );
}
