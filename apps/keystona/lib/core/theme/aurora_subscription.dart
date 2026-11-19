import 'package:flutter/material.dart';

import 'aurora_colors.dart';
import 'aurora_typography.dart';

/// Premium paywall, Plan screen and upgrade-sheet tokens (kit: SettingsPlan,
/// SettingsPremium, TierLimit). Kit px values are logical px at the 390 pt
/// reference width; widgets read them through `context.aurora`.
abstract final class AuroraSubSizes {
  // ── Paywall ──────────────────────────────────────────────────────────────
  /// Gap between the paywall's blocks.
  static const double paywallGap = 22;

  /// Space above the logo row, below the close bar.
  static const double paywallHeaderTop = 30;

  /// Keystona mark next to the wordmark.
  static const double logo = 26;

  /// Outlined feature tile and its glyph.
  static const double featureTile = 36;
  static const double featureGlyph = 18;

  /// Plan radio card: minimum height, ring, radio circle and its dot.
  static const double planCardMin = 68;
  static const double planRing = 2;
  static const double planRingIdle = 1;
  static const double radio = 22;
  static const double radioDot = 10;

  /// Trial timeline bar.
  static const double timelineBar = 4;

  /// Close (X) glyph.
  static const double closeGlyph = 22;

  // ── Plan ─────────────────────────────────────────────────────────────────
  /// Usage meter track.
  static const double meterTrack = 6;

  /// Placeholder card while the plan loads.
  static const double skeletonCard = 260;

  /// Premium plan card border.
  static const double planCardRing = 1.5;

  // ── Upgrade sheet ────────────────────────────────────────────────────────
  /// Row in the sheet's optional item list.
  static const double itemRowMin = 58;

  /// Chevron on an item row.
  static const double itemChevron = 16;
}

/// Time rules of the subscription screens.
abstract final class AuroraSubDurations {
  /// The trial reminder is due this long before the first charge.
  static const Duration reminderLead = Duration(days: 3);

  /// A silenced upgrade gate stays quiet this long after its last dismissal.
  static const Duration throttleWindow = Duration(days: 7);
}

/// Text styles that the shared [AuroraType] set does not have at these sizes.
abstract final class AuroraSubType {
  /// 34/800 -1.2, paywall headline.
  static TextStyle get paywallHeadline => TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.05,
    letterSpacing: -1.2,
    color: AuroraColors.ink,
  );

  /// 28/800 -0.9, Plan screen title.
  static TextStyle get screenTitle => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.9,
    color: AuroraColors.ink,
  );

  /// 24/800 -0.7, upgrade sheet headline.
  static TextStyle get sheetHeadline => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.7,
    color: AuroraColors.ink,
  );

  /// 20/800 -0.5, Plan card title.
  static TextStyle get cardTitle => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AuroraColors.ink,
  );

  /// 30/800 -1, big price on the Plan card.
  static TextStyle get bigPrice => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    color: AuroraColors.ink,
  );

  /// 18/800 -0.4, wordmark.
  static TextStyle get wordmark => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AuroraColors.ink,
  );

  /// 17/800 tabular, plan price.
  static TextStyle get planPrice => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: AuroraColors.ink,
  );

  /// 16/700, plan name.
  static TextStyle get planName => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AuroraColors.ink,
  );

  /// 15/700, feature title.
  static TextStyle get featureTitle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AuroraColors.ink,
  );

  /// 13.5, feature description.
  static TextStyle get featureBody =>
      TextStyle(fontSize: 13.5, height: 1.4, color: AuroraColors.inkBody);

  /// 15 with 1.5 leading, paywall and sheet body.
  static TextStyle get body =>
      TextStyle(fontSize: 15, height: 1.5, color: AuroraColors.inkBody);

  /// 14.5 with 1.5 leading, upgrade sheet body.
  static TextStyle get sheetBody =>
      TextStyle(fontSize: 14.5, height: 1.5, color: AuroraColors.inkBody);

  /// 12.5 with 1.35 leading, timeline text.
  static TextStyle get timelineBody =>
      TextStyle(fontSize: 12.5, height: 1.35, color: AuroraColors.inkBody);

  /// 12.5 with 1.5 leading, paywall fine print.
  static TextStyle get finePrint =>
      TextStyle(fontSize: 12.5, height: 1.5, color: AuroraColors.inkSecondary);

  /// 13, centered line under the Plan CTA.
  static TextStyle get caption =>
      TextStyle(fontSize: 13, color: AuroraColors.inkSecondary);

  /// 10/700 +0.8 tabular, timeline day label and usage values.
  static TextStyle get monoStrong => AuroraType.label.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AuroraColors.ink,
  );

  /// 10/700 +0.6, usage value.
  static TextStyle get usageValue => AuroraType.label.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
  );

  /// 15/600, upgrade item title.
  static TextStyle get itemTitle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AuroraColors.ink,
  );

  /// 14/600 inkSecondary, the Restore link.
  static TextStyle get link =>
      AuroraType.buttonSm.copyWith(color: AuroraColors.inkSecondary);
}
