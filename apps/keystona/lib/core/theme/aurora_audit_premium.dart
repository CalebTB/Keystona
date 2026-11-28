import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Premium unlocked (D12, board MxPremium) layout tokens. Kit px values are
/// logical px at the 390 pt reference width; widgets read them through
/// `context.aurora`.
abstract final class AuroraUnlockSizes {
  /// Minimum height of one feature row in the card.
  static const double rowMin = 66;

  /// Horizontal padding inside a row.
  static const double rowPadH = 16;

  /// Vertical padding inside a row, so large text can grow it.
  static const double rowPadV = 10;

  /// Gap between the lock / check tile and the row text.
  static const double rowGap = 14;

  /// The square the lock and the check share.
  static const double tile = 30;

  /// The lime check circle.
  static const double checkCircle = 28;

  /// Glyph inside the check circle.
  static const double checkGlyph = 15;

  /// The lock glyph before it opens.
  static const double lockGlyph = 22;
}

/// Text styles for the unlocked view.
abstract final class AuroraUnlockType {
  /// 30/800 -1, screen title "Premium".
  static TextStyle get title => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1,
    color: AuroraColors.ink,
  );

  /// 16, muted subtitle under the title.
  static TextStyle get subtitle =>
      TextStyle(fontSize: 16, color: AuroraColors.inkSecondary);

  /// 16/700, feature name (color is animated gray to navy).
  static TextStyle get rowTitle =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  /// 13, feature description.
  static TextStyle get rowBody =>
      TextStyle(fontSize: 13, color: AuroraColors.inkBody);

  /// 14, the renewal line.
  static TextStyle get renewal =>
      TextStyle(fontSize: 14, color: AuroraColors.inkSecondary);

  /// 14/600 cobalt, the Manage link.
  static TextStyle get manage => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AuroraColors.cobalt,
  );
}
