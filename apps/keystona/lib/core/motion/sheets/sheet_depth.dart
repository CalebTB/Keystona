import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// How far the page behind an open sheet has sunk (B3, board TrSheet):
/// 0 = flat, 1 = fully sunk to [AuroraMotion.sheetBehindScale].
///
/// Contract between the motion P1 tracks. `AuroraSheet`'s route drives
/// [SheetDepth.progress] from its own animation (it owns how nested sheets,
/// Reduce Motion and Emergency are handled). The tab shell wraps itself in
/// [SheetDepthScaler]. Keep the [SheetDepthScaler] constructor stable.
abstract final class SheetDepth {
  static final ValueNotifier<double> progress = ValueNotifier<double>(0);

  static final Map<Object, double> _levels = <Object, double>{};
  static bool _publishQueued = false;

  /// Sets how far the sheet [owner] has risen (0 to 1). The page behind sinks
  /// by the deepest open sheet, so stacked sheets keep it sunk until the last
  /// one closes.
  static void set(Object owner, double level) {
    _levels[owner] = level.clamp(0.0, 1.0);
    _publish();
  }

  /// Drops [owner] (closed, popped abruptly or disposed).
  static void remove(Object owner) {
    if (_levels.remove(owner) == null) return;
    _publish();
  }

  /// Forgets every owner. For tests.
  static void reset() {
    _levels.clear();
    progress.value = 0;
  }

  static void _publish() {
    // Never notify while the tree is building or being torn down.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (_publishQueued) return;
      _publishQueued = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _publishQueued = false;
        _write();
      });
      return;
    }
    _write();
  }

  static void _write() {
    var deepest = 0.0;
    for (final level in _levels.values) {
      if (level > deepest) deepest = level;
    }
    progress.value = deepest;
  }
}

/// Scales [child] down as [SheetDepth.progress] rises. Transform only, so
/// the page behind never relayouts while a sheet opens.
class SheetDepthScaler extends StatelessWidget {
  const SheetDepthScaler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: SheetDepth.progress,
      child: RepaintBoundary(child: child),
      builder: (context, depth, child) {
        if (depth == 0) return child!;
        final scale = 1 - (1 - AuroraMotion.sheetBehindScale) * depth;
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}
