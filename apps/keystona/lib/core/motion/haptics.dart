import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/aurora_motion.dart';
import 'emergency_motion_scope.dart';
import 'motion_channel.dart';

/// The haptic moments (spec §1.2). Call sites name the moment, never the
/// impact style.
enum HapticMoment {
  /// Tab change, chip or segment pick, month pick, reorder step.
  selection,

  /// Sheet snaps open, long-press recognised, each arch stone laid.
  light,

  /// Long-press a tab, delete confirmed.
  medium,

  /// Keystone locks, save complete (a firm tap).
  firm,

  /// Save or action complete: the iOS success notification.
  success,

  /// Invalid field, keystone tips out: the iOS warning notification.
  warning,
}

/// Plays a haptic. The default sends it to the device; tests swap in a
/// recorder (`AuroraHaptics.debugDriver`).
abstract interface class HapticDriver {
  void play(HapticMoment moment);
}

/// The one place that talks to the device's haptic engine
/// (`HapticFeedback` is allowed in this file only).
///
/// `success` and `warning` use `UINotificationFeedbackGenerator` over the
/// `keystona/motion` channel. Android, or a channel that fails, falls back to
/// `HapticFeedback` impacts.
class PlatformHapticDriver implements HapticDriver {
  const PlatformHapticDriver();

  @override
  void play(HapticMoment moment) {
    switch (moment) {
      case HapticMoment.selection:
        HapticFeedback.selectionClick();
      case HapticMoment.light:
        HapticFeedback.lightImpact();
      case HapticMoment.medium:
        HapticFeedback.mediumImpact();
      case HapticMoment.firm:
        HapticFeedback.heavyImpact();
      case HapticMoment.success:
        _notify(success: true);
      case HapticMoment.warning:
        _notify(success: false);
    }
  }

  void _notify({required bool success}) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      _fallback(success);
      return;
    }
    MotionChannel.notification(success: success).catchError((Object _) {
      _fallback(success);
    });
  }

  void _fallback(bool success) => success
      ? HapticFeedback.mediumImpact()
      : HapticFeedback.heavyImpact();
}

/// `AuroraHaptics.success(context)` and friends.
///
/// - Silent inside Emergency (R6): under an [EmergencyMotionScope], and while
///   any Emergency screen is on the stack (its sheets and dialogs).
/// - Throttled to one haptic per [AuroraMotion.hapticThrottle].
/// - Fire it from the controller's status or interval callback on the frame
///   the visual lands, not from the tap handler.
abstract final class AuroraHaptics {
  static HapticDriver _driver = const PlatformHapticDriver();
  static final Stopwatch _clock = Stopwatch()..start();
  static Duration? _last;

  /// Replace the driver in tests. Pass null to restore the device driver.
  @visibleForTesting
  static set debugDriver(HapticDriver? driver) =>
      _driver = driver ?? const PlatformHapticDriver();

  static Duration _elapsed() => _clock.elapsed;

  /// Time source for the throttle, replaceable in tests.
  @visibleForTesting
  static Duration Function() debugNow = _elapsed;

  /// Forget the last haptic and restore the real clock, so a test starts
  /// unthrottled.
  @visibleForTesting
  static void debugReset() {
    _last = null;
    debugNow = _elapsed;
  }

  static void selection(BuildContext context) =>
      _fire(context, HapticMoment.selection);
  static void light(BuildContext context) => _fire(context, HapticMoment.light);
  static void medium(BuildContext context) =>
      _fire(context, HapticMoment.medium);
  static void firm(BuildContext context) => _fire(context, HapticMoment.firm);
  static void success(BuildContext context) =>
      _fire(context, HapticMoment.success);
  static void warning(BuildContext context) =>
      _fire(context, HapticMoment.warning);

  static void _fire(BuildContext context, HapticMoment moment) {
    if (EmergencyMotionScope.active || EmergencyMotionScope.isInside(context)) {
      return;
    }
    final now = debugNow();
    final last = _last;
    if (last != null && now - last < AuroraMotion.hapticThrottle) return;
    _last = now;
    _driver.play(moment);
  }
}
