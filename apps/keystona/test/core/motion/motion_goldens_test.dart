import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_pressable.dart';
import 'package:keystona/features/documents/widgets/docs_tab/pulse_dot.dart';
import 'package:keystona/features/home/widgets/setup/setup_pulse_dot.dart';

import '../../support/motion_harness.dart';

/// Golden frames for motion that is transform or painter only, so no platform
/// text and no font drift between machines. Regenerate with:
///   flutter test test/core/motion/motion_goldens_test.dart --update-goldens
/// (or `make motion-goldens UPDATE=1`).
const _frame = Key('frame');

Widget _framed(Widget child) => motionApp(
  RepaintBoundary(
    key: _frame,
    child: ColoredBox(
      color: AuroraColors.paper,
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  ),
);

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byKey(_frame), matchesGoldenFile('../../goldens/motion/$name.png'));

void main() {
  // These tests watch loops run (see test/flutter_test_config.dart).
  setUp(() => debugMotionLoopsEnabled = true);
  tearDown(() => debugMotionLoopsEnabled = false);

  testWidgets('press at 0 / 50 / 100 ms', (tester) async {
    await tester.pumpWidget(
      _framed(
        AuroraPressable(
          onTap: () {},
          child: const DecoratedBox(
            decoration: BoxDecoration(color: AuroraColors.cobalt),
            child: SizedBox(width: 96, height: 48),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AuroraPressable)),
    );
    await pumpAtMs(
      tester,
      [0, 50, 100],
      onFrame: (ms) => _golden(tester, 'press_${ms}ms'),
    );
    await gesture.up();
  });

  testWidgets('circle press settles at 0.96', (tester) async {
    await tester.pumpWidget(
      _framed(
        AuroraPressable(
          onTap: () {},
          circle: true,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: AuroraColors.cobalt,
              shape: BoxShape.circle,
            ),
            child: SizedBox(width: 56, height: 56),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(AuroraPressable)),
    );
    await pumpAtMs(tester, [0, 100], onFrame: (ms) async {});
    await _golden(tester, 'press_circle_100ms');
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      AuroraMotion.pressScaleCircle,
    );
    await gesture.up();
  });

  for (final (name, dot) in [
    ('setup_pulse', const SetupPulseDot()),
    ('docs_pulse', const PulseDot()),
  ]) {
    testWidgets('$name at 0 / 450 / 900 / 1350 ms', (tester) async {
      await tester.pumpWidget(_framed(dot));
      // The loop starts on the first frame after the build.
      await tester.pump();
      await pumpAtMs(
        tester,
        [0, 450, 900, 1350],
        onFrame: (ms) => _golden(tester, '${name}_${ms}ms'),
      );
    });
  }

  testWidgets('pulse rests as a plain dot under Reduce Motion', (tester) async {
    await tester.pumpWidget(
      motionApp(
        RepaintBoundary(
          key: _frame,
          child: const ColoredBox(
            color: AuroraColors.paper,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: SetupPulseDot(),
            ),
          ),
        ),
        reduceMotion: true,
      ),
    );
    await pumpAtMs(tester, [0, 900]);
    await _golden(tester, 'setup_pulse_reduce_motion');
  });
}
