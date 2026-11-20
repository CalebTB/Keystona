import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_pressable.dart';

import '../../support/motion_harness.dart';

double _scale(WidgetTester tester) =>
    tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

Widget _target({bool circle = false, VoidCallback? onTap}) => motionApp(
  AuroraPressable(
    onTap: onTap ?? () {},
    circle: circle,
    child: const SizedBox(width: 80, height: 80),
  ),
);

void main() {
  testWidgets('pressing scales to 0.97 and releasing restores it', (
    tester,
  ) async {
    await tester.pumpWidget(_target());
    expect(_scale(tester), 1.0);
    final g = await tester.startGesture(tester.getCenter(find.byType(AuroraPressable)));
    await tester.pump();
    expect(_scale(tester), AuroraMotion.pressScale);
    await g.up();
    await tester.pump();
    expect(_scale(tester), 1.0);
  });

  testWidgets('a circle button presses to 0.96', (tester) async {
    await tester.pumpWidget(_target(circle: true));
    final g = await tester.startGesture(tester.getCenter(find.byType(AuroraPressable)));
    await tester.pump();
    expect(_scale(tester), AuroraMotion.pressScaleCircle);
    await g.up();
  });

  testWidgets('the press animates over 100 ms on the out curve', (tester) async {
    await tester.pumpWidget(_target());
    final g = await tester.startGesture(tester.getCenter(find.byType(AuroraPressable)));
    await tester.pump();
    final animated = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    expect(animated.duration, AuroraMotion.press);
    expect(animated.curve, AuroraMotion.out);
    await g.up();
  });

  testWidgets('Reduce Motion presses with the 150 ms crossfade length', (
    tester,
  ) async {
    await tester.pumpWidget(
      motionApp(
        AuroraPressable(onTap: () {}, child: const SizedBox(width: 80, height: 80)),
        reduceMotion: true,
      ),
    );
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).duration,
      AuroraMotion.fade,
    );
  });

  testWidgets('a disabled pressable does not scale', (tester) async {
    await tester.pumpWidget(
      motionApp(
        const AuroraPressable(onTap: null, child: SizedBox(width: 80, height: 80)),
      ),
    );
    final g = await tester.startGesture(tester.getCenter(find.byType(AuroraPressable)));
    await tester.pump();
    expect(_scale(tester), 1.0);
    await g.up();
  });

  testWidgets('the hit area does not shrink with the press', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_target(onTap: () => taps++));
    final edge = tester.getTopLeft(find.byType(AuroraPressable)) + const Offset(1, 1);
    final g = await tester.startGesture(edge);
    await tester.pump(const Duration(milliseconds: 100));
    await g.up();
    expect(taps, 1);
  });
}
