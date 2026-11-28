import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_sizes.dart';

/// B2: a detail page that grows out of the card that opened it (board
/// TrHero). A clipped, rounded window opens from [origin] to full screen over
/// [AuroraMotion.cardGrow] on `out`, and closes back into the same rect over
/// [AuroraMotion.cardShrink] on `inn` (R1). The page itself never moves.
///
/// The left-edge swipe drives the shrink with the finger and hands its
/// velocity to a spring. Reduce Motion: a crossfade.
class AuroraCardPage<T> extends Page<T> {
  const AuroraCardPage({
    super.key,
    required this.child,
    required this.origin,
    super.name,
  });

  final Widget child;

  /// The tapped card's rect in global coordinates.
  final Rect origin;

  @override
  Route<T> createRoute(BuildContext context) => AuroraCardRoute<T>(this);
}

class AuroraCardRoute<T> extends PageRoute<T> {
  AuroraCardRoute(AuroraCardPage<T> page) : super(settings: page);

  AuroraCardPage<T> get _page => settings as AuroraCardPage<T>;

  Rect get origin => _page.origin;

  /// The route's controller, for the edge swipe.
  AnimationController? get swipeController => controller;

  bool get _reduce {
    final ctx = navigator?.context;
    return ctx != null && AuroraMotion.of(ctx).reduceMotion;
  }

  @override
  Duration get transitionDuration =>
      _reduce ? AuroraMotion.fade : AuroraMotion.cardGrow;

  @override
  Duration get reverseTransitionDuration =>
      _reduce ? AuroraMotion.fade : AuroraMotion.cardShrink;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: _page.child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final swipe = _EdgeSwipe<T>(route: this);
    if (AuroraMotion.of(context).reduceMotion) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(opacity: animation, child: child),
          swipe,
        ],
      );
    }
    // While the finger (or the release spring) drives the controller the
    // progress is 1:1; the board curves only shape the timed grow and shrink.
    final t = CurvedAnimation(
      parent: animation,
      curve: _SwipeAwareCurve(this, AuroraMotion.out),
      reverseCurve: _SwipeAwareCurve(this, AuroraMotion.inn),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        _Grow(animation: t, origin: origin, child: child),
        swipe,
      ],
    );
  }
}

/// [base] normally; linear while the edge swipe owns the controller. Without
/// this the steep `out` curve maps a slow drag (value 0.6) to about 0.96, so
/// the page looks frozen until the finger is almost at the far side.
class _SwipeAwareCurve extends Curve {
  const _SwipeAwareCurve(this.route, this.base);

  final AuroraCardRoute<dynamic> route;
  final Curve base;

  @override
  double transformInternal(double t) =>
      route.navigator?.userGestureInProgress ?? false ? t : base.transform(t);
}

/// The window that grows from [origin] to the full page.
class _Grow extends StatelessWidget {
  const _Grow({
    required this.animation,
    required this.origin,
    required this.child,
  });

  final Animation<double> animation;
  final Rect origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(
      context.aurora.of(AuroraMotion.cardGrowRadius),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final full = Offset.zero & constraints.biggest;
        // Global rect to this page's local space (the page may sit below a
        // status bar or beside nothing; usually the offset is zero).
        var start = origin;
        final box = context.findRenderObject();
        if (box is RenderBox && box.hasSize && box.attached) {
          start = start.shift(-box.localToGlobal(Offset.zero));
        }
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = animation.value;
            final rect = Rect.lerp(start, full, t)!;
            return Stack(
              children: [
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.all(radius) * (1 - t.clamp(0.0, 1.0)),
                    child: ColoredBox(
                      color: AuroraColors.paper,
                      child: Transform.translate(
                        offset: -rect.topLeft,
                        child: OverflowBox(
                          alignment: Alignment.topLeft,
                          minWidth: full.width,
                          maxWidth: full.width,
                          minHeight: full.height,
                          maxHeight: full.height,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// The left-edge back swipe: the finger drives the route's controller, and
/// the release hands its velocity to [AuroraMotion.spring].
class _EdgeSwipe<T> extends StatefulWidget {
  const _EdgeSwipe({required this.route});

  final AuroraCardRoute<T> route;

  @override
  State<_EdgeSwipe<T>> createState() => _EdgeSwipeState<T>();
}

class _EdgeSwipeState<T> extends State<_EdgeSwipe<T>> {
  bool _active = false;

  NavigatorState? get _nav => widget.route.navigator;
  AnimationController? get _ctl => widget.route.swipeController;

  void _start(DragStartDetails d) {
    final nav = _nav;
    _active =
        nav != null &&
        widget.route.isCurrent &&
        nav.canPop() &&
        !nav.userGestureInProgress &&
        _ctl != null;
    if (_active) nav!.didStartUserGesture();
  }

  void _update(DragUpdateDetails d) {
    final ctl = _ctl;
    if (!_active || ctl == null) return;
    ctl.value -= (d.primaryDelta ?? 0) / MediaQuery.sizeOf(context).width;
  }

  void _end(DragEndDetails d) {
    final nav = _nav;
    final ctl = _ctl;
    if (!_active || nav == null || ctl == null) return;
    _active = false;
    final v = (d.primaryVelocity ?? 0) / MediaQuery.sizeOf(context).width;
    final pop =
        v > AuroraMotion.cardSwipeFlingVelocity ||
        (v.abs() <= AuroraMotion.cardSwipeFlingVelocity &&
            ctl.value < AuroraMotion.cardSwipePopBelow);
    if (pop) nav.pop();
    final spring = SpringSimulation(
      AuroraMotion.spring,
      ctl.value,
      pop ? 0 : 1,
      -v,
    );
    // A pop must end `dismissed` for the route to finalize; animateWith
    // always reports `completed`, which would strand the page at value 0.
    (pop ? ctl.animateBackWith(spring) : ctl.animateWith(spring))
        .whenCompleteOrCancel(nav.didStopUserGesture);
  }

  void _cancel() {
    final nav = _nav;
    final ctl = _ctl;
    if (!_active || nav == null || ctl == null) return;
    _active = false;
    ctl
        .animateWith(SpringSimulation(AuroraMotion.spring, ctl.value, 1, 0))
        .whenCompleteOrCancel(nav.didStopUserGesture);
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    top: 0,
    bottom: 0,
    width: AuroraSizes.minTouch,
    child: GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _start,
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: _cancel,
    ),
  );
}
