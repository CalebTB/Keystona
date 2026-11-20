import 'package:flutter/widgets.dart';

import '../theme/aurora_motion.dart';
import 'motion_flags.dart';

/// Runs a looping [AnimationController] only while a loop is allowed: Reduce
/// Motion off, Low Power Mode off and, when [loopGroup] is set, its flag on.
/// Otherwise the controller rests at 0 (the finished, still state).
///
/// A ticker that is muted (the screen sits in a hidden tab, `TickerMode` off)
/// does not tick, so the loop is also paused offscreen without any code here.
mixin MotionLoopMixin<T extends StatefulWidget> on State<T> {
  /// The controller to repeat.
  AnimationController get loopController;

  /// The flag group that can switch this loop off, if any.
  MotionGroup? get loopGroup => null;

  bool? _looping;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wanted = AuroraMotion.of(context).loops(loopGroup);
    if (wanted == _looping) return;
    final first = _looping == null;
    _looping = wanted;
    // The first start waits for a frame: starting a repeat during the build of
    // a pushed route trips an assertion.
    if (first) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _apply());
    } else {
      _apply();
    }
  }

  void _apply() {
    if (!mounted) return;
    if (_looping ?? false) {
      loopController.repeat();
    } else {
      loopController
        ..stop()
        ..value = 0;
    }
  }
}
