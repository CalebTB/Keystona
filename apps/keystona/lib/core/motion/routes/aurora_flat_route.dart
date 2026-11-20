import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// Builds the transition for an [AuroraFlatRoute]. [reduce] is true under
/// Reduce Motion: the builder should crossfade only.
typedef AuroraTransitionBuilder =
    Widget Function(
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
      bool reduce,
    );

/// A page route with token durations and a custom transition, and none of
/// Cupertino's edge swipe. Base for the step and search pages.
class AuroraFlatRoute<T> extends PageRoute<T> {
  AuroraFlatRoute({
    required Page<T> page,
    required this.child,
    required this.duration,
    required this.reverseDuration,
    required this.transition,
  }) : super(settings: page);

  final Widget child;
  final Duration duration;
  final Duration reverseDuration;
  final AuroraTransitionBuilder transition;

  bool get _reduce {
    final ctx = navigator?.context;
    return ctx != null && AuroraMotion.of(ctx).reduceMotion;
  }

  @override
  Duration get transitionDuration => _reduce ? AuroraMotion.fade : duration;

  @override
  Duration get reverseTransitionDuration =>
      _reduce ? AuroraMotion.fade : reverseDuration;

  @override
  bool get opaque => true;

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
  ) => Semantics(scopesRoute: true, explicitChildNodes: true, child: child);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => transition(
    context,
    animation,
    secondaryAnimation,
    child,
    AuroraMotion.of(context).reduceMotion,
  );
}

/// A plain opacity crossfade driven by [animation] (Reduce Motion path).
Widget auroraFade(Animation<double> animation, Widget child) =>
    FadeTransition(opacity: animation, child: child);
