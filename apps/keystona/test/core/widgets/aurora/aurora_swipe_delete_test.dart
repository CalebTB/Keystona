import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/widgets/aurora/aurora_swipe_delete.dart';

import '../../../support/motion_harness.dart';

const _key = Key('content');
const _width = 390.0;

class _Harness {
  _Harness({this.answer = true});

  bool answer;
  int confirms = 0;
  int deleted = 0;
  Completer<bool>? gate;

  Future<bool> confirm() {
    confirms++;
    final g = gate;
    return g != null ? g.future : Future.value(answer);
  }
}

Widget _app(_Harness h, {bool reduceMotion = false}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: _width,
        child: AuroraSwipeToDelete(
          key: const Key('swipe'),
          confirm: h.confirm,
          onDeleted: () => h.deleted++,
          child: const SizedBox(key: _key, height: 60, child: Text('Row')),
        ),
      ),
    ),
  ),
);

double _x(WidgetTester tester) => tester.getTopLeft(find.byKey(_key)).dx;

Future<void> _swipe(WidgetTester tester, double dx, {double from = 300}) async {
  final g = await tester.startGesture(Offset(from, 30));
  await g.moveBy(Offset(dx * 0.5, 0));
  await g.moveBy(Offset(dx * 0.5, 0));
  await g.up();
}

void main() {
  testWidgets('the row follows the finger 1:1', (tester) async {
    await tester.pumpWidget(_app(_Harness()));
    final g = await tester.startGesture(const Offset(300, 30));
    await g.moveBy(const Offset(-30, 0));
    await tester.pump();
    final a = _x(tester);
    expect(a, lessThan(0));
    await g.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(_x(tester), closeTo(a - 20, 0.01));
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('past half the action: snaps open at 96 and shows Delete', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_Harness()));
    await _swipe(tester, -90);
    await tester.pumpAndSettle();
    expect(_x(tester), closeTo(-96, 0.5));
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('less than half: springs closed', (tester) async {
    await tester.pumpWidget(_app(_Harness()));
    await _swipe(tester, -45);
    await tester.pumpAndSettle();
    expect(_x(tester), closeTo(0, 0.5));
  });

  testWidgets('a swipe starting at the left edge is ignored', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(_app(h));
    await _swipe(tester, -150, from: 10);
    await tester.pumpAndSettle();
    expect(_x(tester), 0);
    expect(h.confirms, 0);
  });

  testWidgets('a swipe to the right does nothing', (tester) async {
    await tester.pumpWidget(_app(_Harness()));
    await _swipe(tester, 80);
    await tester.pumpAndSettle();
    expect(_x(tester), 0);
  });

  testWidgets('tapping Delete asks to confirm; cancel springs back', (
    tester,
  ) async {
    final h = _Harness(answer: false);
    await tester.pumpWidget(_app(h));
    await _swipe(tester, -90);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(h.confirms, 1);
    expect(h.deleted, 0);
    expect(_x(tester), closeTo(0, 0.5));
  });

  testWidgets('a full swipe goes straight to the confirm', (tester) async {
    final h = _Harness(answer: false);
    await tester.pumpWidget(_app(h));
    await _swipe(tester, -300);
    await tester.pumpAndSettle();
    expect(h.confirms, 1);
    expect(_x(tester), closeTo(0, 0.5));
  });

  testWidgets('confirm: medium haptic, slides out in 280 ms, then onDeleted', (
    tester,
  ) async {
    final haptics = recordHaptics();
    final h = _Harness();
    await tester.pumpWidget(_app(h));
    await _swipe(tester, -90);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump();
    expect(haptics.played, [HapticMoment.medium]);

    await tester.pump(const Duration(milliseconds: 140));
    final mid = _x(tester);
    expect(mid, lessThan(-96));
    expect(mid, greaterThan(-_width));
    expect(h.deleted, 0);

    await tester.pump(const Duration(milliseconds: 150));
    expect(_x(tester), closeTo(-_width, 1));
    expect(h.deleted, 1);
  });

  testWidgets('the row stays put while the dialog is open', (tester) async {
    final h = _Harness()..gate = Completer<bool>();
    await tester.pumpWidget(_app(h));
    await _swipe(tester, -300);
    await tester.pump(const Duration(milliseconds: 500));
    final held = _x(tester);
    expect(held, lessThan(-200));
    await tester.pump(const Duration(seconds: 1));
    expect(_x(tester), held);
    h.gate!.complete(false);
    await tester.pumpAndSettle();
    expect(_x(tester), closeTo(0, 0.5));
  });

  testWidgets('Reduce Motion: snaps without travel, delete is a 150 ms fade', (
    tester,
  ) async {
    recordHaptics();
    final h = _Harness();
    await tester.pumpWidget(_app(h, reduceMotion: true));
    await _swipe(tester, -90);
    await tester.pump();
    expect(_x(tester), closeTo(-96, 0.5));
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(_x(tester), closeTo(-96, 0.5), reason: 'no slide');
    expect(h.deleted, 0);
    await tester.pump(const Duration(milliseconds: 80));
    expect(h.deleted, 1);
  });

  testWidgets('B9: the action is deep coral with a white trash icon above '
      'the word Delete', (tester) async {
    await tester.pumpWidget(_app(_Harness()));
    await _swipe(tester, -200);
    await tester.pumpAndSettle();

    final fill = tester
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .where((b) => b.color == AuroraColors.coralDeep);
    expect(fill, isNotEmpty);
    final icon = tester.widget<Icon>(find.byIcon(CupertinoIcons.trash));
    expect(icon.color, AuroraColors.paper);
    expect(
      tester.getCenter(find.byIcon(CupertinoIcons.trash)).dy,
      lessThan(tester.getCenter(find.text('Delete')).dy),
    );
    final label = tester.widget<Text>(find.text('Delete'));
    expect(label.style?.fontWeight, FontWeight.w700);
    expect(label.style?.color, AuroraColors.paper);
  });
}
