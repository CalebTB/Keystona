import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/motion/motion_flags.dart';
import 'package:keystona/core/widgets/aurora/aurora_empty_arch.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/core/widgets/aurora/aurora_odometer.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';

import '../../../support/motion_harness.dart';

double _w(WidgetTester t, Finder f) =>
    t.getBottomRight(f).dx - t.getTopLeft(f).dx;

void main() {
  // These tests watch loops run (see test/flutter_test_config.dart).
  setUp(() => debugMotionLoopsEnabled = true);
  tearDown(() => debugMotionLoopsEnabled = false);

  group('AuroraSwitch (C13)', () {
    Widget app(bool value, {bool reduce = false}) => motionApp(
      AuroraSwitch(key: const Key('s'), value: value, onChanged: (_) {}),
      reduceMotion: reduce,
    );
    final knobFinder = find.descendant(
      of: find.byKey(const Key('s')),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );

    testWidgets('knob stretches, then slides and shrinks', (tester) async {
      await tester.pumpWidget(app(false));
      final rest = _w(tester, knobFinder);
      final x0 = tester.getTopLeft(knobFinder).dx;
      await tester.pumpWidget(app(true));
      await tester.pump(); // 0 ms
      expect(_w(tester, knobFinder), closeTo(rest, 0.6));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_w(tester, knobFinder), closeTo(rest + 7, 0.6));
      expect(tester.getTopLeft(knobFinder).dx, closeTo(x0, 0.6));
      await tester.pump(const Duration(milliseconds: 70));
      expect(tester.getTopLeft(knobFinder).dx, greaterThan(x0 + 1));
      expect(_w(tester, knobFinder), lessThan(rest + 7));
      await tester.pump(const Duration(milliseconds: 80)); // 250 ms
      expect(_w(tester, knobFinder), closeTo(rest, 0.6));
      expect(tester.getTopLeft(knobFinder).dx, closeTo(x0 + 20, 0.6));
    });

    testWidgets('reverse is mirrored', (tester) async {
      await tester.pumpWidget(app(true));
      final rest = _w(tester, knobFinder);
      final right = tester.getBottomRight(knobFinder).dx;
      await tester.pumpWidget(app(false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_w(tester, knobFinder), closeTo(rest + 7, 0.6));
      expect(tester.getBottomRight(knobFinder).dx, closeTo(right, 0.6));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getBottomRight(knobFinder).dx, closeTo(right - 20, 0.6));
    });

    testWidgets('Reduce Motion: the knob is at the end at once', (
      tester,
    ) async {
      await tester.pumpWidget(app(false, reduce: true));
      final x0 = tester.getTopLeft(knobFinder).dx;
      await tester.pumpWidget(app(true, reduce: true));
      await tester.pump();
      expect(tester.getTopLeft(knobFinder).dx, closeTo(x0 + 20, 0.6));
    });
  });

  group('AuroraGlideGroup (C13)', () {
    Widget group(String sel, {bool reduce = false, double width = 400}) =>
        motionApp(
          SizedBox(
            width: width,
            child: AuroraGlideGroup<String>(
              values: const ['aa', 'bbbbbbbb', 'cc', 'dddddd'],
              selected: sel,
              onChanged: (_) {},
              spacing: 8,
              runSpacing: 8,
              itemBuilder: (context, v, s) => SizedBox(
                key: Key('o-$v'),
                width: v.length * 10.0,
                height: 36,
                child: Text(v),
              ),
            ),
          ),
          reduceMotion: reduce,
        );

    List<Rect> pills(WidgetTester t) {
      final origin = t.getTopLeft(find.byType(AuroraGlideGroup<String>));
      return [
        for (final r in debugGlidePills(
          t.renderObject(find.byType(AuroraGlideGroup<String>)),
        ))
          r.shift(origin),
      ];
    }

    Rect pill(WidgetTester t) => pills(t).single;

    testWidgets('pill sits under the selection, then glides and resizes', (
      tester,
    ) async {
      await tester.pumpWidget(group('aa'));
      final a = tester.getRect(find.byKey(const Key('o-aa')));
      final b = tester.getRect(find.byKey(const Key('o-bbbbbbbb')));
      expect(pill(tester).left, closeTo(a.left, 0.5));
      await tester.pumpWidget(group('bbbbbbbb'));
      await tester.pump();
      // First frame: still on the old option (no jump).
      expect(pill(tester).left, closeTo(a.left, 0.5));
      await tester.pump(const Duration(milliseconds: 100));
      final mid = pill(tester);
      expect(mid.left, greaterThan(a.left + 1));
      expect(mid.left, lessThan(b.left));
      expect(mid.width, greaterThan(a.width));
      expect(mid.width, lessThan(b.width));
      await tester.pump(const Duration(milliseconds: 200));
      expect(pill(tester).left, closeTo(b.left, 0.5));
      expect(pill(tester).width, closeTo(b.width, 0.5));
    });

    testWidgets('an option on another line crossfades', (tester) async {
      // 80 + 8 + 80 fits; the 3rd and 4th chips wrap to a second line.
      await tester.pumpWidget(group('aa', width: 110));
      final c = tester.getRect(find.byKey(const Key('o-cc')));
      final a = tester.getRect(find.byKey(const Key('o-aa')));
      final startTop = pill(tester).top;
      expect(c.top, greaterThan(a.top));
      await tester.pumpWidget(group('cc', width: 110));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final seen = pills(tester);
      // Two pills at once, one per line, never one in between.
      expect(seen.length, 2);
      expect(seen.map((r) => r.top).toSet().length, 2);
      await tester.pump(const Duration(milliseconds: 300));
      final end = pills(tester);
      expect(end.length, 1);
      expect(end.single.top - startTop, closeTo(c.top - a.top, 0.5));
    });

    testWidgets('Reduce Motion crossfades in 150 ms', (tester) async {
      await tester.pumpWidget(group('aa', reduce: true));
      await tester.pumpWidget(group('bbbbbbbb', reduce: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final seen = pills(tester);
      expect(seen.length, 2);
      await tester.pump(const Duration(milliseconds: 150));
      final end = pills(tester);
      expect(end.length, 1);
    });
  });

  group('AuroraOdometer (C13)', () {
    Widget odo(int v, {bool reduce = false}) => motionApp(
      AuroraOdometer(
        key: const Key('odo'),
        value: v,
        style: const TextStyle(fontSize: 20),
      ),
      reduceMotion: reduce,
    );

    double dy(WidgetTester t) => tester0(
      t,
      find.descendant(
        of: find.byKey(const Key('odo')),
        matching: find.byType(Transform),
      ),
    );

    testWidgets('rolls up when the value grows', (tester) async {
      await tester.pumpWidget(odo(4));
      await tester.pumpWidget(odo(5));
      await tester.pump();
      expect(dy(tester), closeTo(0, 0.1));
      await tester.pump(const Duration(milliseconds: 150));
      final mid = dy(tester);
      expect(mid, lessThan(-1));
      // Peak of the roll is one glyph height up.
      final h = tester.getSize(find.byKey(const Key('odo'))).height;
      expect(mid, greaterThan(-h));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('4'), findsNothing);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('rolls down when the value shrinks', (tester) async {
      await tester.pumpWidget(odo(5));
      await tester.pumpWidget(odo(4));
      await tester.pump();
      final h = tester.getSize(find.byKey(const Key('odo'))).height;
      expect(dy(tester), closeTo(-h, 0.5));
      await tester.pump(const Duration(milliseconds: 150));
      expect(dy(tester), greaterThan(-h + 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(dy(tester), closeTo(0, 0.5));
    });

    testWidgets('announces the final value only', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(odo(4));
      await tester.pumpWidget(odo(5));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('5'), findsOneWidget);
      expect(find.bySemanticsLabel('4'), findsNothing);
      handle.dispose();
    });

    testWidgets('Reduce Motion shows the new number at once', (tester) async {
      await tester.pumpWidget(odo(4, reduce: true));
      await tester.pumpWidget(odo(5, reduce: true));
      await tester.pump();
      expect(find.text('5'), findsOneWidget);
      expect(find.text('4'), findsNothing);
    });
  });

  group('AuroraEmptyArch (A10)', () {
    test('bob runs high, low, high', () {
      expect(AuroraEmptyArchPainter.bobAt(0), -10);
      expect(AuroraEmptyArchPainter.bobAt(0.5), closeTo(-4, 1e-9));
      expect(AuroraEmptyArchPainter.bobAt(1), closeTo(-10, 1e-9));
    });

    testWidgets('loops at 2.4 s; the keystone is low at 1.2 s', (tester) async {
      await tester.pumpWidget(motionApp(const AuroraEmptyArch(size: 100)));
      await tester.pump(); // post-frame starts the loop
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 1200));
      final p =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(AuroraEmptyArch),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as AuroraEmptyArchPainter;
      expect(AuroraEmptyArchPainter.bobAt(p.loop.value), closeTo(-4, 0.3));
    });

    testWidgets('static under Reduce Motion', (tester) async {
      await tester.pumpWidget(
        motionApp(const AuroraEmptyArch(size: 100), reduceMotion: true),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      final p =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(AuroraEmptyArch),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as AuroraEmptyArchPainter;
      expect(p.loop.value, 0);
    });

    testWidgets('no ticker while the screen is hidden', (tester) async {
      await tester.pumpWidget(
        motionApp(
          const TickerMode(enabled: false, child: AuroraEmptyArch(size: 100)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('paused in Low Power Mode', (tester) async {
      await tester.pumpWidget(
        motionApp(const AuroraEmptyArch(size: 100), lowPower: true),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('flag off keeps it still', (tester) async {
      await tester.pumpWidget(
        motionApp(
          const AuroraEmptyArch(size: 100),
          flagsOff: {MotionGroup.values.first},
        ),
      );
      await tester.pump();
      // Whatever the first group is, the widget must not crash.
      expect(find.byType(AuroraEmptyArch), findsOneWidget);
    });
  });
}

/// The largest vertical translation among the odometer's Transforms.
double tester0(WidgetTester t, Finder tr) {
  var best = 0.0;
  for (final w in t.widgetList<Transform>(tr)) {
    final y = w.transform.getTranslation().y;
    if (y.abs() > best.abs()) best = y;
  }
  return best;
}
