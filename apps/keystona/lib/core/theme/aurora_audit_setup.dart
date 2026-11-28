import 'package:flutter/animation.dart';

import 'aurora_motion.dart';

/// Motion audit fixes (Home setup guide, A8): the parts the board does not
/// time because the board never changes layout. Everything else is
/// [AuroraMotionSetup].
abstract final class AuroraAuditSetup {
  /// The setup area swapping layout (day one, card, one-liner, finished,
  /// normal Home): a crossfade while the height glides.
  static const Duration swap = Duration(milliseconds: 320);
  static const Curve swapCurve = AuroraMotion.out;

  /// "No animation" for an `AnimatedSize`: a zero duration finishes inside
  /// layout (an assertion), so the size follows on the next frame instead.
  static const Duration instant = Duration(microseconds: 1);

  /// The one-liner's progress ring filling from the old fraction to the new.
  static const Duration ringFill = Duration(milliseconds: 420);
  static const Curve ringCurve = AuroraMotionSetup.layCurve;

  /// How long "Your home is set up." stays after it has risen, before Home
  /// moves on to its normal layout.
  static const Duration finishHold = Duration(milliseconds: 1400);
}
