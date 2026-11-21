import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/motion/motion_debug.dart';
import 'package:keystona/core/motion/motion_flags.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/documents/widgets/docs_tab/pulse_dot.dart';
import 'package:keystona/features/home/widgets/setup/setup_pulse_dot.dart';

import '../../support/motion_harness.dart';

MotionSettings _read(WidgetTester tester) =>
    AuroraMotion.of(tester.element(find.byKey(_probe)));

const _probe = Key('probe');

void main() {
  // These tests watch loops run (see test/flutter_test_config.dart).
  setUp(() => debugMotionLoopsEnabled = true);
  tearDown(() => debugMotionLoopsEnabled = false);

  testWidgets('reads Reduce Motion from the platform setting', (tester) async {
    await tester.pumpWidget(
      motionApp(const SizedBox(key: _probe), reduceMotion: true),
    );
    final m = _read(tester);
    expect(m.reduceMotion, isTrue);
    expect(m.animates(), isFalse);
    expect(m.duration(AuroraMotion.push), AuroraMotion.fade);
    expect(m.jump(AuroraMotion.push), Duration.zero);
  });

  testWidgets('full motion keeps the token duration', (tester) async {
    await tester.pumpWidget(motionApp(const SizedBox(key: _probe)));
    final m = _read(tester);
    expect(m.animates(), isTrue);
    expect(m.loops(), isTrue);
    expect(m.duration(AuroraMotion.push), AuroraMotion.push);
    expect(m.jump(AuroraMotion.push), AuroraMotion.push);
  });

  testWidgets('a flag group that is off takes only that group', (tester) async {
    await tester.pumpWidget(
      motionApp(const SizedBox(key: _probe), flagsOff: {MotionGroup.blur}),
    );
    final m = _read(tester);
    expect(m.groupEnabled(MotionGroup.blur), isFalse);
    expect(m.groupEnabled(MotionGroup.arch), isTrue);
    expect(m.animates(MotionGroup.blur), isFalse);
    expect(m.animates(MotionGroup.arch), isTrue);
    expect(m.duration(AuroraMotion.sheetIn, group: MotionGroup.blur),
        AuroraMotion.fade);
    expect(m.duration(AuroraMotion.sheetIn), AuroraMotion.sheetIn);
  });

  testWidgets('every group is on by default', (tester) async {
    await tester.pumpWidget(motionApp(const SizedBox(key: _probe)));
    for (final g in MotionGroup.values) {
      expect(_read(tester).groupEnabled(g), isTrue, reason: g.name);
    }
  });

  testWidgets('low power comes from the native channel', (tester) async {
    logPlatformHaptics(lowPower: true);
    // No lowPower override: the real provider asks the channel.
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MotionScope(child: child!),
          home: const SizedBox(key: _probe),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(_read(tester).lowPower, isTrue);
    expect(_read(tester).loops(), isFalse);
    expect(_read(tester).animates(), isTrue, reason: 'one-shots still play');
  });

  testWidgets('low power is read again when the app resumes', (tester) async {
    var answer = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('keystona/motion'),
          (call) async => answer,
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('keystona/motion'), null),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MotionScope(child: child!),
          home: const SizedBox(key: _probe),
        ),
      ),
    );
    await tester.pump();
    expect(_read(tester).lowPower, isFalse);

    answer = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(_read(tester).lowPower, isTrue);
  });

  testWidgets('without a scope it falls back to the platform setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const SizedBox(key: _probe),
      ),
    );
    expect(_read(tester).reduceMotion, isTrue);
    expect(_read(tester).lowPower, isFalse);
  });

  testWidgets('the debug overrides drive the scope (debug builds)', (
    tester,
  ) async {
    await tester.pumpWidget(motionApp(const SizedBox(key: _probe)));
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(_probe)),
    );
    container.read(motionDebugProvider.notifier)
      ..setReduceMotion(true)
      ..setGroup(MotionGroup.chart, enabled: false);
    await tester.pump();
    final m = _read(tester);
    expect(m.reduceMotion, isTrue);
    expect(m.groupEnabled(MotionGroup.chart), isFalse);
    container.read(motionDebugProvider.notifier).reset();
    await tester.pump();
    expect(_read(tester).reduceMotion, isFalse);
  });

  group('looping pulse dots', () {
    for (final (name, dot) in [
      ('Home setup', const SetupPulseDot()),
      ('Docs expiring', const PulseDot()),
    ]) {
      testWidgets('$name pulses by default', (tester) async {
        await tester.pumpWidget(motionApp(dot));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, greaterThan(0));
      });

      testWidgets('$name rests under Reduce Motion', (tester) async {
        await tester.pumpWidget(motionApp(dot, reduceMotion: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('$name rests in Low Power Mode', (tester) async {
        await tester.pumpWidget(motionApp(dot, lowPower: true));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('$name pauses when its ticker is muted', (tester) async {
        await tester.pumpWidget(
          motionApp(TickerMode(enabled: false, child: dot)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, 0);
      });

      testWidgets('$name stops and restarts when Reduce Motion flips', (
        tester,
      ) async {
        await tester.pumpWidget(motionApp(dot));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, greaterThan(0));

        final notifier = ProviderScope.containerOf(
          tester.element(find.byType(Scaffold)),
        ).read(motionDebugProvider.notifier);
        notifier.setReduceMotion(true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, 0);

        notifier.setReduceMotion(false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.binding.transientCallbackCount, greaterThan(0));
      });
    }
  });
}
