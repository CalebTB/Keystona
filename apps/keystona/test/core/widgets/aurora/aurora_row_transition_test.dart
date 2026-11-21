import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_flash.dart';
import 'package:keystona/core/widgets/aurora/aurora_row_transition.dart';

import '../../../support/motion_harness.dart';

const _rowHeight = 60.0;

Widget _rows(
  List<String> ids, {
  String? flash,
  Set<Object> slidOut = const {},
  bool reduceMotion = false,
}) => motionApp(
  SizedBox(
    width: 300,
    child: AuroraAnimatedRows<String>(
      items: ids,
      keyOf: (id) => id,
      flashKey: flash,
      slidOutKeys: slidOut,
      builder: (context, id) =>
          SizedBox(key: Key('row-$id'), height: _rowHeight, child: Text(id)),
    ),
  ),
  reduceMotion: reduceMotion,
);

double _slot(WidgetTester tester, String id) => tester
    .getSize(
      find.ancestor(
        of: find.byKey(Key('row-$id')),
        matching: find.byType(AuroraRowExit),
      ),
    )
    .height;

double _left(WidgetTester tester, String id) =>
    tester.getTopLeft(find.byKey(Key('row-$id'))).dx;

void main() {
  testWidgets('first build shows rows without animating', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b']));
    expect(_slot(tester, 'a'), _rowHeight);
    expect(_slot(tester, 'b'), _rowHeight);
  });

  testWidgets('insert: height and opacity 0 to full over 330 ms', (
    tester,
  ) async {
    await tester.pumpWidget(_rows(['a']));
    await tester.pumpWidget(_rows(['a', 'b']));
    await tester.pump();
    expect(_slot(tester, 'b'), 0);

    await tester.pump(const Duration(milliseconds: 165));
    final mid = _slot(tester, 'b');
    expect(mid, closeTo(_rowHeight * AuroraMotion.out.transform(0.5), 2));
    expect(mid, inExclusiveRange(0, _rowHeight));

    await tester.pump(const Duration(milliseconds: 165));
    expect(_slot(tester, 'b'), _rowHeight);
    expect(_slot(tester, 'a'), _rowHeight);
    await tester.pumpAndSettle();
  });

  testWidgets('the inserted row is the one that flashes, after the insert', (
    tester,
  ) async {
    await tester.pumpWidget(_rows(['a']));
    await tester.pumpWidget(_rows(['a', 'b'], flash: 'b'));
    await tester.pump();
    final flashes = tester
        .widgetList<AuroraFlash>(find.byType(AuroraFlash))
        .toList();
    expect(flashes.map((f) => f.active), [false, true]);
    await tester.pumpAndSettle();
  });

  testWidgets('remove: slides out left (x at 140 ms), then collapses', (
    tester,
  ) async {
    await tester.pumpWidget(_rows(['a', 'b', 'c']));
    final x0 = _left(tester, 'b');
    await tester.pumpWidget(_rows(['a', 'c']));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 140));
    // Halfway through the 280 ms slide: `inn` at 0.5 of the row width.
    expect(
      _left(tester, 'b') - x0,
      closeTo(-300 * AuroraMotion.inn.transform(0.5), 3),
    );
    expect(
      _slot(tester, 'b'),
      _rowHeight,
      reason: 'height holds while sliding',
    );

    await tester.pump(const Duration(milliseconds: 140));
    expect(_left(tester, 'b') - x0, closeTo(-300, 1));
    expect(_slot(tester, 'b'), closeTo(_rowHeight, 0.1));

    await tester.pump(const Duration(milliseconds: 160));
    expect(_slot(tester, 'b'), inExclusiveRange(0, _rowHeight));

    await tester.pump(const Duration(milliseconds: 170));
    expect(find.byKey(const Key('row-b')), findsNothing);
    expect(_slot(tester, 'c'), _rowHeight);
    await tester.pumpAndSettle();
  });

  testWidgets('a row that already slid out starts at the collapse', (
    tester,
  ) async {
    await tester.pumpWidget(_rows(['a', 'b']));
    await tester.pumpWidget(_rows(['a'], slidOut: {'b'}));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(_slot(tester, 'b'), inExclusiveRange(0, _rowHeight));
    await tester.pump(const Duration(milliseconds: 170));
    expect(find.byKey(const Key('row-b')), findsNothing);
  });

  testWidgets('a removed row that comes back inserts again', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b']));
    await tester.pumpWidget(_rows(['a']));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(_rows(['a', 'b']));
    await tester.pump();
    expect(_slot(tester, 'b'), 0);
    await tester.pumpAndSettle();
    expect(_slot(tester, 'b'), _rowHeight);
  });

  testWidgets('Reduce Motion: no travel, a 150 ms crossfade', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b'], reduceMotion: true));
    final x0 = _left(tester, 'b');
    await tester.pumpWidget(_rows(['a'], reduceMotion: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(_left(tester, 'b'), x0);
    expect(_slot(tester, 'b'), _rowHeight);
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const Key('row-b')), findsNothing);

    await tester.pumpWidget(_rows(['a', 'c'], reduceMotion: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(_slot(tester, 'c'), _rowHeight, reason: 'no size animation');
    await tester.pumpAndSettle();
  });

  group('AuroraRowEnterOnce (B4 on a self-managed list)', () {
    Widget once({required bool active, bool reduceMotion = false}) =>
        motionApp(
          SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AuroraRowEnterOnce(
                  active: active,
                  decoration: const BoxDecoration(color: Color(0xFFFFFFFF)),
                  child: const SizedBox(
                    key: Key('row-new'),
                    height: _rowHeight,
                  ),
                ),
              ],
            ),
          ),
          reduceMotion: reduceMotion,
        );

    double height(WidgetTester tester) => tester
        .getSize(
          find.ancestor(
            of: find.byKey(const Key('row-new')),
            matching: find.byType(AuroraRowEnter),
          ),
        )
        .height;

    testWidgets('a new row grows in over 330 ms, then is at rest', (
      tester,
    ) async {
      await tester.pumpWidget(once(active: true));
      expect(height(tester), 0, reason: 'starts collapsed');
      await tester.pump(); // post-frame start
      await tester.pump(const Duration(milliseconds: 165));
      final mid = height(tester);
      expect(mid, greaterThan(0));
      expect(mid, lessThan(_rowHeight));
      await tester.pump(const Duration(milliseconds: 200));
      expect(height(tester), _rowHeight);
      expect(find.byType(AuroraFlash), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('an existing row shows at rest with no motion', (
      tester,
    ) async {
      await tester.pumpWidget(once(active: false));
      expect(height(tester), _rowHeight);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Reduce Motion: full height at once, a fade only', (
      tester,
    ) async {
      await tester.pumpWidget(once(active: true, reduceMotion: true));
      await tester.pump();
      expect(height(tester), _rowHeight, reason: 'no size animation');
      await tester.pumpAndSettle();
    });
  });
}
