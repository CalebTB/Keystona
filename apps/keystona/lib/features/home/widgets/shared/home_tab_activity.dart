import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Whether Home is the tab on screen right now. Read when a change is
/// observed, never watched: pages pushed on Home's branch still count as Home
/// (the motion then plays as the user comes back), another tab does not.
abstract final class HomeTabActivity {
  static const int homeTab = 0;

  /// Tests set this instead of building a router shell.
  @visibleForTesting
  static bool? debugActive;

  static bool of(BuildContext context) {
    final forced = debugActive;
    if (forced != null) return forced;
    final shell = StatefulNavigationShell.maybeOf(context);
    return shell == null || shell.currentIndex == homeTab;
  }
}
