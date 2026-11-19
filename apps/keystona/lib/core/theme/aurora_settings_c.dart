import 'package:flutter/painting.dart';

import 'aurora_colors.dart';

/// Export and Delete tokens (Sprint 7 Track C). Kit px values are logical px at
/// the 390 pt reference width; widgets read sizes through `context.aurora`.
abstract final class AuroraSettingsCSizes {
  /// Report preview page (kit 108 x 140) as width and aspect ratio.
  static const double previewWidth = 108;
  static const double previewAspect = 108 / 140;
  static const double previewPad = 10;
  static const double previewGap = 5;
  static const double previewRule = 3;
  static const double previewChip = 10;
  static const double previewGrid = 26;
  static const double previewGridCell = 5;
  static const double previewLogo = 8;

  /// Outlined icon tile on a "More exports" row.
  static const double rowTile = 32;
  static const double rowGlyph = 17;
  static const double rowMinHeight = 64;

  /// Icon beside the "Your data is always yours" title.
  static const double shieldGlyph = 20;

  /// Premium pill lock glyph and the 2x2 stat grid gap.
  static const double pillLock = 11;
  static const double statGap = 8;

  /// Calendar glyph in the 30-days note.
  static const double windowGlyph = 18;

  /// Skeleton block heights.
  static const double skeletonCard = 220;
  static const double skeletonRows = 130;
  static const double skeletonYours = 150;

  /// Delete confirmation field.
  static const double wordSpacing = 2;
}

/// Preview-page text styles (smaller than any `AuroraType`).
abstract final class AuroraSettingsCType {
  /// 28 / 800 / -0.9: the pushed Settings screen title.
  static TextStyle get title => const TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.9,
    color: AuroraColors.ink,
  );

  /// 17 / 800: card title.
  static TextStyle get cardTitle => const TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.3,
    color: AuroraColors.ink,
  );

  /// 18 / 800: stat number.
  static TextStyle get statNumber => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AuroraColors.ink,
  );

  /// 22 / 800 / -0.6: dialog title.
  static TextStyle get dialogTitle => const TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.6,
    color: AuroraColors.ink,
  );

  /// 16 / 700 / +2: the typed confirmation word.
  static TextStyle get word => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: AuroraSettingsCSizes.wordSpacing,
    color: AuroraColors.ink,
  );

  static TextStyle get previewBrand => const TextStyle(
    fontSize: 6.5,
    fontWeight: FontWeight.w800,
    color: AuroraColors.ink,
  );

  static TextStyle get previewTitle => const TextStyle(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: AuroraColors.ink,
  );
}

abstract final class AuroraSettingsCColors {
  /// Dialog barrier (kit ink 55%).
  static const Color barrier = Color(0x8C071238);

  /// Blueprint grid on the report preview (cobalt 15%).
  static const Color previewGrid = Color(0x262540D8);

  /// Placeholder rule lines on the preview (ink 15%).
  static const Color previewRule = Color(0x26071238);
}

abstract final class AuroraSettingsCShadows {
  /// The report page floating on the card.
  static const List<BoxShadow> preview = <BoxShadow>[
    BoxShadow(color: Color(0x29071238), blurRadius: 18, offset: Offset(0, 6)),
  ];
}

/// Opacity of a locked export row.
abstract final class AuroraSettingsCOpacity {
  static const double locked = 0.75;
}

/// Limits that are logic, not layout.
abstract final class AuroraSettingsCLimits {
  /// Rows read for the tasks CSV.
  static const int csvRows = 5000;

  /// Days the kit promises the emailed copy within.
  static const Duration emailWithin = Duration(days: 2);

  /// Days an account can be restored.
  static const Duration deletionWindow = Duration(days: 30);

  /// A request younger than this blocks another one (server rate limit).
  static const Duration exportCooldown = Duration(hours: 24);
}
