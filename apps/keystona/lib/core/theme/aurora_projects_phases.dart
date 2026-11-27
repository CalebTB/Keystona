import 'package:flutter/painting.dart';

import 'aurora_colors.dart';

/// Sprint 5 Phases (PhasesEditor, PhaseEdit, the ProjectDetail Phases panel):
/// sizes in logical px at the 390 pt reference width. Widgets read them
/// through `context.aurora` and use them as minimums, never as fixed sizes.
abstract final class AuroraPhaseSizes {
  /// Status mark (circle) on an editor row and on a panel row.
  static const double mark = 22;
  static const double markPanel = 24;

  /// Dot inside the Active mark and check inside the Done mark.
  static const double markDot = 8;
  static const double markCheck = 12;

  /// Thin budget / progress bars.
  static const double barHeight = 6;

  /// Longest the per-row money bar grows.
  static const double moneyBarMaxWidth = 120;

  /// Minimum row height in reorder mode and on the panel.
  static const double rowMinHeight = 64;

  /// Minimum height of one option in the row's status control.
  static const double segmentHeight = 34;

  /// Pill buttons inside an expanded row.
  static const double actionHeight = 40;

  /// Left inset of the expanded part (under the name).
  static const double detailIndent = 46;

  /// Gap and padding of the status segmented control.
  static const double segmentGap = 4;
  static const double segmentPad = 3;

  /// Numbered circle on a reorder row (MxReorder), before text scaling.
  static const double number = 30;

  /// Icons.
  static const double addIcon = 18;
  static const double gripIcon = 18;
  static const double noteIcon = 18;

  /// Dashes of the "Add a phase" field and of a disabled status option.
  static const double dashLength = 5;
  static const double dashGap = 4;

  /// Overview card placeholder while loading.
  static const double summarySkeleton = 120;

  /// Text scale from which the two date fields stack instead of sitting side by side.
  static const double stackTextScale = 1.3;

  /// Lines the "What happens" box grows to.
  static const int descriptionLines = 5;

}

/// Radii.
abstract final class AuroraPhaseRadius {
  /// One option inside the row's segmented control.
  static const BorderRadius segment = BorderRadius.all(Radius.circular(9));
}

/// Shadow of a row lifted by a drag (cobalt ring is drawn beside it).
abstract final class AuroraPhaseShadows {
  static const List<BoxShadow> lift = [
    BoxShadow(
      color: Color(0x2E071238),
      blurRadius: 28,
      offset: Offset(0, 10),
    ),
  ];

  /// Ring color of the lifted row.
  static const Color liftRing = AuroraColors.cobalt;
}

/// Type of the Phases screens.
abstract final class AuroraPhaseType {
  /// 28 / 800, tracking -0.9: the "Phases" page title.
  static TextStyle get title => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );
}
