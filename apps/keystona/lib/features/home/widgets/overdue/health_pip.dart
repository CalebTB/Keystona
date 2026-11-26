import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';

/// Where the C1 pip lands: the score number inside the Home Health card.
/// The hero registers a key for its number while it is mounted; with no
/// card on screen (the Tasks tab) [rect] is null and no pip flies.
abstract final class HealthPipTarget {
  static final List<GlobalKey> _keys = <GlobalKey>[];

  static void register(GlobalKey key) => _keys.add(key);

  static void unregister(GlobalKey key) => _keys.remove(key);

  static final List<VoidCallback> _landings = <VoidCallback>[];

  /// The Health card listens for the pip landing (its 2.5 % pulse).
  static void registerLanding(VoidCallback onLand) => _landings.add(onLand);

  static void unregisterLanding(VoidCallback onLand) =>
      _landings.remove(onLand);

  /// Tells every card on screen the pip arrived.
  static void landed() {
    for (final cb in List<VoidCallback>.of(_landings)) {
      cb();
    }
  }

  /// The score number's rectangle in global coordinates, or null.
  static Rect? rect() {
    for (final key in _keys.reversed) {
      final box = key.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        return box.localToGlobal(Offset.zero) & box.size;
      }
    }
    return null;
  }
}

/// The lime pip of C1: an overlay entry that arcs from [from] to the Health
/// card on a quadratic path (`out` to the middle, `inn` into the card).
abstract final class HealthPip {
  /// Flies a pip from [from] to the card. Returns false (nothing flies)
  /// when no card is on screen or Reduce Motion is on.
  static bool fly(BuildContext context, Offset from) {
    if (!AuroraMotion.of(context).animates()) return false;
    final target = HealthPipTarget.rect();
    if (target == null) return false;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return false;
    final a = context.aurora;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _PipFlight(
        from: from,
        to: target.center,
        lift: a.of(AuroraMotionTasks.pipArcLift),
        size: a.of(AuroraMotionTasks.pipSize),
        onDone: () {
          if (entry.mounted) entry.remove();
          entry.dispose();
        },
      ),
    );
    overlay.insert(entry);
    return true;
  }
}

class _PipFlight extends StatefulWidget {
  const _PipFlight({
    required this.from,
    required this.to,
    required this.lift,
    required this.size,
    required this.onDone,
  });

  final Offset from;
  final Offset to;
  final double lift;
  final double size;
  final VoidCallback onDone;

  @override
  State<_PipFlight> createState() => _PipFlightState();
}

class _PipFlightState extends State<_PipFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionTasks.pipFlight,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      HealthPipTarget.landed();
      widget.onDone();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// `out` for the first half of the flight, `inn` for the second.
  static double _progress(double t) => t < 0.5
      ? 0.5 * AuroraMotion.out.transform(t * 2)
      : 0.5 + 0.5 * AuroraMotion.inn.transform((t - 0.5) * 2);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final p = _progress(t);
            final mid = Offset.lerp(widget.from, widget.to, 0.5)!;
            final control = mid - Offset(0, widget.lift);
            final q = 1 - p;
            final pos =
                widget.from * (q * q) +
                control * (2 * q * p) +
                widget.to * (p * p);
            final scale = t < 0.5
                ? Tween<double>(
                    begin: AuroraMotionTasks.pipScaleStart,
                    end: AuroraMotionTasks.pipScaleMid,
                  ).transform(t * 2)
                : Tween<double>(
                    begin: AuroraMotionTasks.pipScaleMid,
                    end: AuroraMotionTasks.pipScaleEnd,
                  ).transform((t - 0.5) * 2);
            final half = widget.size / 2;
            return Stack(
              children: [
                Positioned(
                  left: pos.dx - half,
                  top: pos.dy - half,
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AuroraColors.lime,
                        border: Border.all(
                          color: AuroraColors.olive,
                          width: AuroraMotionTasks.pipRing,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
