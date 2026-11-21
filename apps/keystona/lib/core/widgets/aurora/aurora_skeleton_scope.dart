import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// The one shimmer clock for the whole app (C10).
///
/// Mounted once above the router. It ticks only while at least one visible
/// skeleton is subscribed, so nothing runs when no skeleton is on screen, and
/// every card shares the same phase. Reduce Motion and Low Power Mode keep it
/// still (the cards then paint their static base).
class AuroraSkeletonScope extends StatefulWidget {
  const AuroraSkeletonScope({super.key, required this.child});

  final Widget child;

  /// The shared shimmer handle above [context], or null when there is none.
  /// Does not register a dependency on rebuilds (the handle never changes).
  static AuroraShimmer? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_ShimmerInherited>()?.shimmer;

  @override
  State<AuroraSkeletonScope> createState() => _AuroraSkeletonScopeState();
}

/// What a skeleton card holds on to: the phase (0..1) and a subscription.
abstract interface class AuroraShimmer {
  /// 0..1 across one sweep, shared by every card.
  Animation<double> get phase;

  /// A card became visible. Pair with [unsubscribe].
  void subscribe();

  /// A card went away or was hidden.
  void unsubscribe();
}

class _AuroraSkeletonScopeState extends State<AuroraSkeletonScope>
    with SingleTickerProviderStateMixin
    implements AuroraShimmer {
  late final AnimationController _controller;
  int _subscribers = 0;
  bool _syncQueued = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AuroraMotion.shimmer,
    );
  }

  @override
  Animation<double> get phase => _controller;

  @override
  void subscribe() {
    _subscribers++;
    _queueSync();
  }

  @override
  void unsubscribe() {
    _subscribers--;
    _queueSync();
  }

  // Cards subscribe while the tree builds; start or stop after the frame.
  void _queueSync() {
    if (_syncQueued) return;
    _syncQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncQueued = false;
      if (mounted) _sync();
    });
  }

  void _sync() {
    final run = _subscribers > 0 && AuroraMotion.of(context).loops();
    if (run) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce Motion or Low Power changed: apply it.
    if (_subscribers > 0) _queueSync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Depend on the motion settings so didChangeDependencies fires on change.
    AuroraMotion.of(context);
    return _ShimmerInherited(shimmer: this, child: widget.child);
  }
}

class _ShimmerInherited extends InheritedWidget {
  const _ShimmerInherited({required this.shimmer, required super.child});

  final AuroraShimmer shimmer;

  @override
  bool updateShouldNotify(_ShimmerInherited old) => shimmer != old.shimmer;
}
