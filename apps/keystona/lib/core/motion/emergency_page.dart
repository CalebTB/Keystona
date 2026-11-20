import 'package:flutter/cupertino.dart';

import 'emergency_motion_scope.dart';

/// A page for an `/emergency/**` route: a hard cut, 0 ms in and out (R6), with
/// the screen wrapped in [EmergencyMotionScope].
///
/// It is a [CupertinoPage] with zero durations, so the iOS edge swipe back
/// still works as a gesture; the page itself never animates.
class EmergencyPage<T> extends CupertinoPage<T> {
  EmergencyPage({
    super.key,
    required Widget child,
    super.fullscreenDialog,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(child: EmergencyMotionScope(child: child));

  @override
  Route<T> createRoute(BuildContext context) => _EmergencyRoute<T>(this);
}

class _EmergencyRoute<T> extends PageRoute<T>
    with CupertinoRouteTransitionMixin<T> {
  _EmergencyRoute(EmergencyPage<T> page)
    : super(settings: page, fullscreenDialog: page.fullscreenDialog);

  EmergencyPage<T> get _page => settings as EmergencyPage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  String? get title => _page.title;

  @override
  bool get maintainState => _page.maintainState;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;
}
