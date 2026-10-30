import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 6 Home tab, setup states (day one, mid setup, sparse), in logical px
/// at the 390 pt reference width. Read through `context.aurora`; use as
/// minimums (rows and cards grow with text).
abstract final class AuroraSetupSizes {
  // ── Empty score card (day one) ────────────────────────────────────────────
  static const double emptyCardPad = 16;
  static const double emptyCardGap = 14;
  static const double emptyRing = 60;
  static const double emptyTextGap = 4;
  static const double dashLength = 6;
  static const double dashGap = 4;

  // ── Get set up panel (day one) ────────────────────────────────────────────
  static const double panelGap = 14;
  static const double panelHeadGap = 6;
  static const double barGap = 4;
  static const double barCountGap = 10;
  static const double barHeightDay = 6;
  static const double barHeightGuide = 5;
  static const double ctaGap = 4;

  // ── Step rows ─────────────────────────────────────────────────────────────
  static const double circleDay = 24;
  static const double circleGuide = 26;
  static const double circleRingStroke = 3;
  static const double checkGlyphDay = 14;
  static const double checkGlyphGuide = 15;
  static const double rowMinDay = 64;
  static const double rowMinGuide = 60;
  static const double rowPadV = 11;
  static const double rowPadH = 14;
  static const double rowGapDay = 16;
  static const double rowGapGuide = 12;
  static const double rowTextGap = 3;
  static const double rowChevron = 18;
  static const double rowChevronGap = 10;

  // ── Checklist card (mid setup) ────────────────────────────────────────────
  static const double cardHeadPadTop = 16;
  static const double cardHeadPadH = 16;
  static const double cardHeadPadBottom = 12;
  static const double cardHeadGap = 10;
  static const double eyebrowGap = 8;
  static const double eyebrowDotGap = 7;
  static const double eyebrowDot = 7;
  static const double pulseRing = 6;
  static const double hideGap = 4;

  // ── One-liner (sparse) ────────────────────────────────────────────────────
  static const double oneLinerPadV = 12;
  static const double oneLinerPadH = 14;
  static const double headerGap = 8;
  static const double hideLinkMin = 44;
}

abstract final class AuroraSetupColors {
  /// Ink 25%: the dash of the empty score card.
  static const Color emptyDash = Color(0x40071238);

  /// Ink 60% and 65%: sub copy and helper copy.
  static const Color subCopy = Color(0x99071238);
  static const Color helperCopy = Color(0xA6071238);

  /// Ink 45%: the struck-through title of a finished step.
  static const Color doneTitle = Color(0x73071238);

  /// Ink 8%: ghost rings of the empty score card.
  static const Color ghostRingTrack = Color(0x14071238);

  /// Ink 50%: the small "Hide" link.
  static const Color hideSmall = Color(0x80071238);
}

abstract final class AuroraSetupType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// 20px 700 −0.5 section heading ("Three steps to your first score").
  static TextStyle get heading => const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.5,
    color: AuroraColors.ink,
  );

  /// 13.5px sub copy under the heading.
  static TextStyle get subCopy => const TextStyle(
    fontSize: 13.5,
    height: 1.5,
    color: AuroraSetupColors.subCopy,
  );

  /// 13px helper copy in the checklist card.
  static TextStyle get helper => const TextStyle(
    fontSize: 13,
    height: 1.45,
    color: AuroraSetupColors.helperCopy,
  );

  /// 10px 600 +0.6 "0 OF 3 DONE" / "ABOUT 6 MIN LEFT".
  static TextStyle get count => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AuroraColors.inkSecondary,
  );

  /// 14px 600 step title (day one).
  static TextStyle get stepTitleDay => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );

  /// 14.5px 700 step title (guide card and one-liner).
  static TextStyle get stepTitleGuide => const TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    color: AuroraColors.ink,
  );

  /// 10px mono meta under a step title; weight 500 on day one, 600 in the
  /// guide (pass the color with `copyWith`).
  static TextStyle stepMeta({required bool guide}) => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: guide ? FontWeight.w600 : FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.3,
    color: AuroraColors.inkSecondary,
  );

  /// 11px 800 number inside a step circle.
  static TextStyle get circleNumber => TextStyle(
    fontFeatures: _tabular,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    color: AuroraColors.ink,
  );

  /// 20px 700 "1 of 4 done".
  static TextStyle get doneHeader => const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AuroraColors.ink,
  );

  /// 10px 700 +1.2 coral eyebrow ("SET UP YOUR HOME").
  static TextStyle get pulseEyebrow => TextStyle(
    fontFeatures: _tabular,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AuroraColors.coralDeep,
  );

  /// 13px 600 "Hide the setup guide".
  static TextStyle get hideLink => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AuroraColors.inkSecondary,
  );

  /// 12px 600 "Hide" beside "FINISH SETTING UP".
  static TextStyle get hideSmall => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AuroraSetupColors.hideSmall,
  );

  /// 34px 800 rounded dash of the empty score card.
  static TextStyle get emptyDash => const TextStyle(
    fontFamilyFallback: ['SF Pro Rounded', 'Roboto'],
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1,
    color: AuroraSetupColors.emptyDash,
  );

  /// 13px caption of the empty score card.
  static TextStyle get emptyCaption =>
      const TextStyle(fontSize: 13, color: AuroraSetupColors.subCopy);
}
