import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Motion audit fixes (Docs and shared dialogs): values taken from the boards.
abstract final class AuroraAuditDocs {
  /// B9 swipe Delete action: gap between the trash icon and the word.
  static const double swipeDeleteGap = 2;

  /// B9 swipe Delete action label: 13/700, white.
  static TextStyle get swipeDeleteLabel => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AuroraColors.paper,
  );

  /// Docs skeleton: the thin "All expiring dates" line and the "See all" link.
  static const double skelLinkBarHeight = 12;
  static const double skelLinkBarWidthFactor = 0.45;
  static const double skelSeeAllWidth = 56;
  static const double skelLabelBarHeight = 10;
  static const double skelLabelBarWidth = 110;

  /// D3 peek placeholder page: text lines drawn while nothing has decoded yet.
  static const int peekPlaceholderLines = 9;
  static const double peekPlaceholderLineHeight = 10;
  static const double peekPlaceholderInset = 24;
  static const double peekPlaceholderGap = 14;
  static const double peekPlaceholderTitleHeight = 16;
  static const double peekPlaceholderTitleWidthFactor = 0.55;
  static const double peekPlaceholderLastLineWidthFactor = 0.6;
}
