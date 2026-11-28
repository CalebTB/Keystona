import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';

/// The viewer a D3 peek pops open into. Forward is instant (the peek has
/// already grown to full screen); Back shrinks the page into the row it came
/// from, or fades when that row is gone (spec D3, boards MxPeek / MxViewer).
///
/// [rowRect] is asked once, when the pop starts, so a list that moved while the
/// viewer was open is re-measured. Null means the row no longer exists.
class PeekViewerRoute extends PageRouteBuilder<void> {
  PeekViewerRoute({
    required WidgetBuilder builder,
    required this.rowRect,
    required Duration shrink,
  }) : super(
         opaque: true,
         transitionDuration: Duration.zero,
         reverseTransitionDuration: shrink,
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, _, child) =>
             _PeekShrink(animation: animation, rowRect: rowRect, child: child),
       );

  final Rect? Function() rowRect;
}

class _PeekShrink extends StatefulWidget {
  const _PeekShrink({
    required this.animation,
    required this.rowRect,
    required this.child,
  });

  final Animation<double> animation;
  final Rect? Function() rowRect;
  final Widget child;

  @override
  State<_PeekShrink> createState() => _PeekShrinkState();
}

class _PeekShrinkState extends State<_PeekShrink> {
  Rect? _target;

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_status);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_status);
    super.dispose();
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.reverse) return;
    // Re-measure now: the row is where it is after the viewer, not before.
    setState(() => _target = widget.rowRect());
    if (_target != null) return;
    // The list under the viewer may only have rebuilt its rows by the next
    // frame; look once more before settling for the fade.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _target != null) return;
      final late = widget.rowRect();
      if (late != null) setState(() => _target = late);
    });
  }

  @override
  Widget build(BuildContext context) {
    final target = _target;
    final motion = AuroraMotion.of(context);
    if (target == null || !motion.animates()) {
      return FadeTransition(opacity: widget.animation, child: widget.child);
    }
    final a = context.aurora;
    final size = MediaQuery.sizeOf(context);
    final full = Offset.zero & size;
    final curved = CurvedAnimation(
      parent: widget.animation,
      curve: AuroraMotionDocs.peekShrinkCurve,
    );
    final radiusFrom = a.of(AuroraMotionDocs.peekRowRadius);
    final radiusTo = a.of(AuroraMotionDocs.peekFullRadius);
    return AnimatedBuilder(
      animation: curved,
      child: SizedBox.fromSize(size: size, child: widget.child),
      builder: (context, child) {
        final t = curved.value;
        final rect = Rect.lerp(target, full, t)!;
        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  radiusFrom + (radiusTo - radiusFrom) * t,
                ),
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
