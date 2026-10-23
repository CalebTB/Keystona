import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 4 Track B (Emergency contacts) sizes, in logical px at the 390 pt
/// reference width. Read through `context.aurora`; use as minimums.
abstract final class AuroraContactSizes {
  /// Gap between the blocks of a contacts screen.
  static const double sectionGap = 22;

  /// Bottom padding under the last block.
  static const double bottomPad = 28;

  /// Initials avatar in a list row.
  static const double avatar = 40;

  /// Initials avatar on the detail hero.
  static const double heroAvatar = 76;

  /// Minimum height of a list row.
  static const double rowMin = 66;

  /// Minimum height of a "work at your home" style row.
  static const double detailRowMin = 58;

  /// Search field minimum height.
  static const double searchHeight = 46;

  /// Call / Text / Pin buttons on the detail screen.
  static const double actionHeight = 54;

  /// Phone glyph in the round call button.
  static const double callGlyph = 18;

  /// Glyph in the detail action buttons.
  static const double actionGlyph = 19;

  /// Usage meter bar.
  static const double meterWidth = 64;
  static const double meterHeight = 6;

  /// Skeleton row blocks.
  static const double skeletonBar = 12;

  /// Minimum height of a section label row.
  static const double labelMin = 20;

  /// Skeleton heights on the detail page.
  static const double skeletonName = 26;
  static const double skeletonCard = 150;

  /// Number of skeleton rows.
  static const int skeletonRows = 5;

  /// Rows of the pinned / everyone-else cards drawn by the skeleton.
  static const double skeletonLine = 14;

  /// Search icon.
  static const double searchIcon = 18;

  /// Pick-from-phone button minimum height.
  static const double pickButton = 46;

  /// Category chip height in the form.
  static const double formChip = 36;

  /// Width factors for skeleton lines (proportion of the text column).
  static const double skeletonTitleFraction = 0.55;
  static const double skeletonMetaFraction = 0.38;

  /// Flex of the Call / Text / Pin cells (2fr 1fr 1fr).
  static const int callFlex = 2;
  static const int smallActionFlex = 1;

  /// Phone digits a contact number needs.
  static const int phoneDigits = 10;
}

/// Type styles specific to the contacts screens.
abstract final class AuroraContactType {
  /// 28 / 800 — "Who to call".
  static TextStyle get pageTitle => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );

  /// 26 / 800 — contact name on the detail hero.
  static TextStyle get heroTitle => const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.8,
        color: AuroraColors.ink,
      );

  /// 15 / 600 — row name.
  static TextStyle get rowName => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// 13 / 700 — initials in a list avatar.
  static TextStyle get initials => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 26 / 800 — initials on the hero avatar.
  static TextStyle get heroInitials => const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: AuroraColors.paper,
      );

  /// 14 / 600 — values in the numbers card and row amounts.
  static TextStyle get value => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AuroraColors.ink,
      );

  /// 14.5 / 400 — notes.
  static TextStyle get notes => const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AuroraColors.ink,
      );

  /// 12 / 600 — Text and Pin button labels.
  static TextStyle get actionLabel => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 16 / 700 — the Call button.
  static TextStyle get callLabel => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.paper,
      );

  /// 15 / 600 — top-bar action ("Edit"), remove link.
  static TextStyle get barAction => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.cobalt,
      );

  /// 14 — empty search copy.
  static TextStyle get noMatch => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AuroraColors.inkSecondary,
      );

  /// 14.5 / 600 — usage meter line.
  static TextStyle get meterTitle => const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );
}
