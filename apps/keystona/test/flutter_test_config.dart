import 'dart:async';

import 'package:keystona/core/motion/motion_loop.dart';

/// Runs before every test file. Looping animations (empty-state arch, pulse
/// dots) rest still so `pumpAndSettle` settles; a test of a loop opts back
/// in with `debugMotionLoopsEnabled = true` (and resets it in tearDown).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  debugMotionLoopsEnabled = false;
  await testMain();
}
