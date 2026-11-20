import 'package:flutter/cupertino.dart';

import '../../theme/aurora_motion.dart';

/// B1: the page for every pushed route. A [CupertinoPage] whose route has
/// token durations (push 350 / pop 300; fullscreen dialogs sheetIn 420 /
/// sheetOut 280). The native edge swipe and its velocity hand-off stay.
///
/// Reduce Motion: a [AuroraMotion.fade] crossfade. The edge swipe still
/// tracks the finger (R8).
class AuroraPage<T> extends CupertinoPage<T> {
  const AuroraPage({
    super.key,
    required super.child,
    super.fullscreenDialog,
    super.name,
    super.arguments,
    super.restorationId,
  });

  @override
  Route<T> createRoute(BuildContext context) => AuroraRoute<T>(this);
}

class AuroraRoute<T> extends PageRoute<T>
    with CupertinoRouteTransitionMixin<T> {
  AuroraRoute(AuroraPage<T> page)
    : super(settings: page, fullscreenDialog: page.fullscreenDialog);

  AuroraPage<T> get _page => settings as AuroraPage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  String? get title => _page.title;

  @override
  bool get maintainState => _page.maintainState;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';

  bool get _reduce {
    final ctx = navigator?.context;
    return ctx != null && AuroraMotion.of(ctx).reduceMotion;
  }

  @override
  Duration get transitionDuration => _reduce
      ? AuroraMotion.fade
      : (fullscreenDialog ? AuroraMotion.sheetIn : AuroraMotion.push);

  @override
  Duration get reverseTransitionDuration => _reduce
      ? AuroraMotion.fade
      : (fullscreenDialog ? AuroraMotion.sheetOut : AuroraMotion.pop);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!AuroraMotion.of(context).reduceMotion) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    // Keep the edge-swipe detector, pin the slide, crossfade instead.
    final gesture = CupertinoRouteTransitionMixin.buildPageTransitions<T>(
      this,
      context,
      const AlwaysStoppedAnimation<double>(1),
      const AlwaysStoppedAnimation<double>(0),
      child,
    );
    return FadeTransition(opacity: animation, child: gesture);
  }
}
