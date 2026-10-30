import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 6 Home tab, shared pieces (header, hero, quick actions, This week
/// panel, banners), in logical px at the 390 pt reference width. Read through
/// `context.aurora`; use as minimums (cards grow with text).
abstract final class AuroraHomeTabSizes {
  // ── Page ──────────────────────────────────────────────────────────────────
  static const double pageTop = 28;
  static const double pageBottom = 24;

  /// Gap between the page's sections.
  static const double sectionGap = 20;

  // ── Header ────────────────────────────────────────────────────────────────
  static const double headerGap = 6;
  static const double bellDot = 8;
  static const double bellDotTop = 10;
  static const double bellDotRight = 11;
  static const double bellDotBorder = 2;

  // ── Hero ──────────────────────────────────────────────────────────────────
  static const double heroPadTop = 14;
  static const double heroPadBottom = 4;
  static const double heroGap = 10;
  static const double heroRowGap = 14;
  static const double heroTextGap = 4;
  static const double heroNumberGap = 8;
  static const double heroChevron = 18;
  static const double homeRowChevron = 14;
  static const double homeRowIcon = 16;
  static const double homeRowGap = 10;
  static const double agingDot = 6;
  static const double agingGap = 5;

  /// Ring geometry as fractions of the ring diameter (kit viewBox 104:
  /// radii 44, 31 and 18, stroke 9).
  static const double ringStrokeFraction = 0.0865;
  static const double ringOuterFraction = 0.423;
  static const double ringMiddleFraction = 0.298;
  static const double ringInnerFraction = 0.173;

  // ── Quick actions ─────────────────────────────────────────────────────────
  static const double quickItemWidth = 80;
  static const double quickGap = 6;
  static const double quickPadH = 12;
  static const double quickIcon = 22;

  // ── This week panel ───────────────────────────────────────────────────────
  static const double segmentHeight = 36;
  static const double panelGap = 10;
  static const double rowGap = 6;
  static const double rowPadV = 11;
  static const double rowPadH = 12;
  static const double rowTileGlyph = 16;
  static const double rowIconGap = 10;
  static const double rowTextGap = 2;
  static const double insightGap = 3;
  static const double doneGlyph = 16;
  static const double seeAllMin = 44;

  // ── Banner ────────────────────────────────────────────────────────────────
  static const double bannerHide = 44;
  static const double bannerHideGlyph = 16;
  static const double bannerDot = 6;
  static const double bannerTextGap = 3;

  // ── Skeleton ──────────────────────────────────────────────────────────────
  static const double skeletonHero = 150;
  static const double skeletonCard = 190;
  static const double skeletonRow = 56;
  static const double skeletonBar = 44;
  static const double skeletonTitle = 28;
  static const int skeletonRows = 3;
  static const double skeletonTitleWidth = 0.55;
}

abstract final class AuroraHomeTabColors {
  /// White 80% / 85% / 30% on the coral hero.
  static const Color onCoralEyebrow = Color(0xCCFFFFFF);
  static const Color onCoralMeta = Color(0xD9FFFFFF);
  static const Color onCoralDivider = Color(0x4DFFFFFF);
  static const Color onCoralChevron = Color(0xD9FFFFFF);
}

abstract final class AuroraHomeTabType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 11.5px 500 mono-ish subtitle under the greeting (ink 55%).
  static TextStyle get subtitle => TextStyle(
    fontFeatures: _tabular,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AuroraColors.inkSecondary,
  );

  /// 10px 600 +1.2 eyebrow on paper (date line). Uppercase at call site.
  static TextStyle get eyebrow => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 1.2,
    color: AuroraColors.inkSecondary,
  );

  /// 10px 600 +1.2 eyebrow on the coral hero.
  static TextStyle get heroEyebrow =>
      eyebrow.copyWith(color: AuroraHomeTabColors.onCoralEyebrow);

  /// 11px 700 +0.6 trend label.
  static TextStyle get heroTrend => TextStyle(
    fontFeatures: _tabular,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AuroraColors.paper,
  );

  /// 10px 600 +0.6 pillar line.
  static TextStyle get heroPillars => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.6,
    color: AuroraHomeTabColors.onCoralMeta,
  );

  /// 13px 600 "Your home" row.
  static TextStyle get homeRow => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AuroraColors.paper,
  );

  /// 9px 700 +0.6 chip on the coral hero ("1 AGING", "+ ADD MORE").
  static TextStyle get heroChip => TextStyle(
    fontFeatures: _tabular,
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AuroraColors.paper,
  );

  /// 12px 600 quick action label.
  static TextStyle get quickLabel => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );

  /// 12.5px 600 segment label.
  static TextStyle get segment =>
      const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600);

  /// 12.5px 600 row title (700 for today's row via copyWith).
  static TextStyle get rowTitle => const TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );

  /// 10px 700 date at the right of a row.
  static TextStyle get rowDate => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AuroraColors.inkSecondary,
  );

  /// 13px 600 link ("See all 5 tasks").
  static TextStyle get link => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AuroraColors.coral,
  );

  /// 13px helper copy under a panel ("That's all for now ...").
  static TextStyle get note => const TextStyle(
    fontSize: 13,
    height: 1.5,
    color: AuroraColors.inkSecondary,
  );

  /// 14px 700 insight title.
  static TextStyle get insightTitle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AuroraColors.ink,
  );

  /// 12px detail under an insight or banner title.
  static TextStyle get detail =>
      const TextStyle(fontSize: 12, height: 1.4, color: AuroraColors.inkBody);
}
