import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/motion/low_power.dart';
import 'package:keystona/core/motion/motion_channel.dart';
import 'package:keystona/core/motion/motion_flags.dart';
import 'package:keystona/core/motion/motion_scope.dart';

/// Pumps to each absolute timestamp in [ms] (milliseconds after now), in
/// order, so a test can look at a frame at 0, 210, 400 and 740 ms:
///
/// ```dart
/// await pumpAtMs(tester, [0, 50, 100], onFrame: (ms) async { ... });
/// ```
///
/// [onFrame] runs after each pump (a golden, an expectation). Timestamps must
/// not decrease.
Future<void> pumpAtMs(
  WidgetTester tester,
  List<int> ms, {
  Future<void> Function(int ms)? onFrame,
}) async {
  var now = 0;
  for (final t in ms) {
    assert(t >= now, 'pumpAtMs timestamps must not decrease');
    await tester.pump(Duration(milliseconds: t - now));
    now = t;
    if (onFrame != null) await onFrame(t);
  }
}

/// Flags with chosen groups switched off.
class FakeMotionFlags implements MotionFlags {
  const FakeMotionFlags({this.off = const <MotionGroup>{}});

  final Set<MotionGroup> off;

  @override
  bool isEnabled(MotionGroup group) => !off.contains(group);
}

/// Low Power Mode fixed for a test.
class FixedLowPower extends LowPower {
  FixedLowPower(this.value);

  final bool value;

  @override
  bool build() => value;
}

/// Records the haptics that actually fire (after the Emergency and throttle
/// checks), in order.
class HapticsRecorder implements HapticDriver {
  final List<HapticMoment> played = <HapticMoment>[];

  bool get isEmpty => played.isEmpty;

  @override
  void play(HapticMoment moment) => played.add(moment);
}

/// Routes [AuroraHaptics] to a [HapticsRecorder] for the current test and
/// restores the device driver afterwards. The throttle starts clear; set
/// `AuroraHaptics.debugNow` to move its clock.
HapticsRecorder recordHaptics() {
  final recorder = HapticsRecorder();
  AuroraHaptics.debugDriver = recorder;
  AuroraHaptics.debugReset();
  addTearDown(() {
    AuroraHaptics.debugDriver = null;
    AuroraHaptics.debugReset();
  });
  return recorder;
}

/// Everything that reached the platform layer: `HapticFeedback` calls (they
/// use the `flutter/platform` channel) and `keystona/motion` calls.
class PlatformHapticLog {
  final List<MethodCall> platform = <MethodCall>[];
  final List<MethodCall> motion = <MethodCall>[];

  /// Haptic calls only (`HapticFeedback.vibrate`).
  List<MethodCall> get haptics =>
      platform.where((c) => c.method == 'HapticFeedback.vibrate').toList();

  /// True when nothing haptic reached the platform.
  bool get silent =>
      haptics.isEmpty &&
      motion.every((c) => c.method == 'isLowPowerMode');
}

/// Mocks both channels for the current test. [lowPower] answers
/// `isLowPowerMode`; [motionFails] makes the success and warning calls throw.
PlatformHapticLog logPlatformHaptics({
  bool lowPower = false,
  bool motionFails = false,
}) {
  final log = PlatformHapticLog();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    log.platform.add(call);
    return null;
  });
  messenger.setMockMethodCallHandler(MotionChannel.channel, (call) async {
    log.motion.add(call);
    if (call.method == 'isLowPowerMode') return lowPower;
    if (motionFails) throw PlatformException(code: 'failed');
    return null;
  });
  addTearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    messenger.setMockMethodCallHandler(MotionChannel.channel, null);
  });
  return log;
}

/// A [MaterialApp] with the real [MotionScope] above [home], with Reduce
/// Motion, Low Power Mode and flag groups set. Use [wrap] to add more
/// overrides or scopes.
Widget motionApp(
  Widget home, {
  bool reduceMotion = false,
  bool lowPower = false,
  Set<MotionGroup> flagsOff = const <MotionGroup>{},
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: [
      motionFlagsProvider.overrideWithValue(FakeMotionFlags(off: flagsOff)),
      lowPowerProvider.overrideWith(() => FixedLowPower(lowPower)),
      ...overrides,
    ],
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: MotionScope(child: child!),
      ),
      home: Scaffold(body: Center(child: home)),
    ),
  );
}

/// Runs [body] with the platform forced to [platform].
Future<void> withPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}
