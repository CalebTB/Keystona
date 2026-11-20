import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/emergency_motion_scope.dart';
import 'package:keystona/core/motion/haptics.dart';

import '../../support/motion_harness.dart';

const _probe = Key('probe');

Future<BuildContext> _pump(WidgetTester tester, {bool emergency = false}) async {
  Widget child = const SizedBox(key: _probe);
  if (emergency) child = EmergencyMotionScope(child: child);
  await tester.pumpWidget(MaterialApp(home: child));
  return tester.element(find.byKey(_probe));
}

void main() {
  testWidgets('each moment reaches the driver', (tester) async {
    final recorder = recordHaptics();
    final context = await _pump(tester);
    var t = Duration.zero;
    AuroraHaptics.debugNow = () => t;
    for (final fire in <void Function(BuildContext)>[
      AuroraHaptics.selection,
      AuroraHaptics.light,
      AuroraHaptics.medium,
      AuroraHaptics.firm,
      AuroraHaptics.success,
      AuroraHaptics.warning,
    ]) {
      fire(context);
      t += const Duration(milliseconds: 60);
    }
    expect(recorder.played, HapticMoment.values);
  });

  testWidgets('throttled to one per 50 ms', (tester) async {
    final recorder = recordHaptics();
    final context = await _pump(tester);
    var t = Duration.zero;
    AuroraHaptics.debugNow = () => t;
    AuroraHaptics.light(context);
    t = const Duration(milliseconds: 49);
    AuroraHaptics.light(context);
    expect(recorder.played, hasLength(1));
    t = const Duration(milliseconds: 50);
    AuroraHaptics.light(context);
    expect(recorder.played, hasLength(2));
    // Stones laid 70 ms apart all pass.
    t = const Duration(milliseconds: 120);
    AuroraHaptics.light(context);
    expect(recorder.played, hasLength(3));
  });

  testWidgets('silent under an EmergencyMotionScope', (tester) async {
    final recorder = recordHaptics();
    final context = await _pump(tester, emergency: true);
    AuroraHaptics.success(context);
    AuroraHaptics.warning(context);
    AuroraHaptics.selection(context);
    expect(recorder.isEmpty, isTrue);
  });

  testWidgets('silent for a sheet opened from Emergency, then back on', (
    tester,
  ) async {
    final recorder = recordHaptics();
    // A scope on the stack, and a context that is NOT under it (a sheet).
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: const [
            EmergencyMotionScope(child: SizedBox()),
            SizedBox(key: _probe),
          ],
        ),
      ),
    );
    AuroraHaptics.light(tester.element(find.byKey(_probe)));
    expect(recorder.isEmpty, isTrue);

    await tester.pumpWidget(const MaterialApp(home: SizedBox(key: _probe)));
    AuroraHaptics.light(tester.element(find.byKey(_probe)));
    expect(recorder.played, [HapticMoment.light]);
  });

  group('the device driver', () {
    testWidgets('impact and selection use HapticFeedback', (tester) async {
      final log = logPlatformHaptics();
      final context = await _pump(tester);
      var t = Duration.zero;
      AuroraHaptics.debugNow = () => t;
      addTearDown(AuroraHaptics.debugReset);
      for (final fire in <void Function(BuildContext)>[
        AuroraHaptics.selection,
        AuroraHaptics.light,
        AuroraHaptics.medium,
        AuroraHaptics.firm,
      ]) {
        fire(context);
        t += const Duration(milliseconds: 60);
      }
      expect(log.haptics.map((c) => c.arguments), [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
      expect(log.motion, isEmpty);
    });

    testWidgets('success and warning use the iOS notification channel', (
      tester,
    ) async {
      await withPlatform(TargetPlatform.iOS, () async {
        final log = logPlatformHaptics();
        final context = await _pump(tester);
        var t = Duration.zero;
        AuroraHaptics.debugNow = () => t;
        addTearDown(AuroraHaptics.debugReset);
        AuroraHaptics.success(context);
        t += const Duration(milliseconds: 60);
        AuroraHaptics.warning(context);
        await tester.pump();
        expect(log.motion.map((c) => c.method), [
          'notificationSuccess',
          'notificationWarning',
        ]);
        expect(log.haptics, isEmpty);
      });
    });

    testWidgets('a failing channel falls back to impacts', (tester) async {
      await withPlatform(TargetPlatform.iOS, () async {
        final log = logPlatformHaptics(motionFails: true);
        final context = await _pump(tester);
        var t = Duration.zero;
        AuroraHaptics.debugNow = () => t;
        addTearDown(AuroraHaptics.debugReset);
        AuroraHaptics.success(context);
        t += const Duration(milliseconds: 60);
        AuroraHaptics.warning(context);
        await tester.pump();
        await tester.pump();
        expect(log.haptics.map((c) => c.arguments), [
          'HapticFeedbackType.mediumImpact',
          'HapticFeedbackType.heavyImpact',
        ]);
      });
    });

    testWidgets('Android never calls the channel', (tester) async {
      await withPlatform(TargetPlatform.android, () async {
        final log = logPlatformHaptics();
        final context = await _pump(tester);
        AuroraHaptics.success(context);
        await tester.pump();
        expect(log.motion, isEmpty);
        expect(log.haptics.map((c) => c.arguments), [
          'HapticFeedbackType.mediumImpact',
        ]);
      });
    });
  });
}
