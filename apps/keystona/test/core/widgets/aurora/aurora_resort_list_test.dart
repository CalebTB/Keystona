import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_resort_list.dart';

import '../../../support/motion_harness.dart';

const _ids = ['a', 'b', 'c', 'd'];

Widget _list(Set<String> shown, {bool reduce = false}) => motionApp(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 200,
      child: AuroraResortList<String>(
        items: _ids,
        keyOf: (s) => s,
        isVisible: shown.contains,
        builder: (context, s) =>
            SizedBox(key: Key('row-$s'), height: 50, child: Text(s)),
      ),
    ),
  ),
  reduceMotion: reduce,
);

double _y(WidgetTester t, String id) =>
    t.getTopLeft(find.byKey(Key('row-$id'))).dy;

RenderResortColumn _column(WidgetTester t) =>
    t.renderObject<RenderResortColumn>(find.byType(AuroraResortList<String>));

double _opacity(WidgetTester t, String id) =>
    _column(t).debugRowState(id)!.opacity;

void main() {
  testWidgets('first frame of a filter has no jump', (tester) async {
    await tester.pumpWidget(_list({'a', 'b', 'c', 'd'}));
    final y0 = _y(tester, 'a');
    final before = {for (final i in _ids) i: _y(tester, i) - y0};
    await tester.pumpWidget(_list({'c', 'd'}));
    await tester.pump(); // 0 ms
    for (final i in _ids) {
      expect(_y(tester, i) - y0, closeTo(before[i]!, 0.01), reason: i);
    }
    expect(tester.getSize(find.byType(AuroraResortList<String>)).height, 200);
  });

  testWidgets('matching rows slide to their slots, staggered; others fade', (
    tester,
  ) async {
    await tester.pumpWidget(_list({'a', 'b', 'c', 'd'}));
    final y0 = _y(tester, 'a');
    await tester.pumpWidget(_list({'c', 'd'}));
    await tester.pump();
    await pumpAtMs(
      tester,
      [200],
      onFrame: (_) async {
        final c = _y(tester, 'c') - y0;
        final d = _y(tester, 'd') - y0;
        // Remaining distance: c (rank 0) is further along than d (30 ms later).
        final remC = c;
        final remD = d - 50;
        expect(remC, greaterThan(0));
        expect(remC, lessThan(100));
        expect(remD, lessThan(100));
        expect(remC, lessThan(remD));
        // a and b are faded out by 150 ms and no longer painted.
        expect(find.byKey(const Key('row-a')).hitTestable(), findsNothing);
      },
    );
    await pumpAtMs(tester, [400, 650], onFrame: (_) async {});
    expect(_y(tester, 'c') - y0, closeTo(0, 0.5));
    expect(_y(tester, 'd') - y0, closeTo(50, 0.5));
    expect(tester.getSize(find.byType(AuroraResortList<String>)).height, 100);
  });

  testWidgets('rows that no longer match fade over 150 ms', (tester) async {
    await tester.pumpWidget(_list({'a', 'b', 'c', 'd'}));
    await tester.pumpWidget(_list({'c', 'd'}));
    await tester.pump();
    expect(_opacity(tester, 'a'), closeTo(1, 0.01));
    await tester.pump(const Duration(milliseconds: 60));
    final mid = _opacity(tester, 'a');
    expect(mid, lessThan(1));
    expect(mid, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 150));
    expect(_opacity(tester, 'a'), lessThan(0.01));
  });

  testWidgets(
    'back to All: rows slide down, hidden rows fade in after 100 ms',
    (tester) async {
      await tester.pumpWidget(_list({'c', 'd'}));
      await tester.pumpWidget(_list({'a', 'b', 'c', 'd'}));
      await tester.pump();
      final y0 = _y(tester, 'c') - 0; // c starts at the top slot
      // 0 ms: c still at the top, a and b not shown yet.
      expect(_opacity(tester, 'a'), lessThan(0.01));
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacity(tester, 'a'), lessThan(0.01)); // fade starts at 100 ms
      await tester.pump(const Duration(milliseconds: 150)); // 200 ms
      expect(_opacity(tester, 'a'), greaterThan(0.05));
      expect(_y(tester, 'c'), greaterThan(y0));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_y(tester, 'c') - _y(tester, 'a'), closeTo(100, 0.5));
      expect(_opacity(tester, 'a'), closeTo(1, 0.01));
    },
  );

  testWidgets('stagger is capped at the first 8 rows', (tester) async {
    expect(ResortTimeline.delayMs(0), 0);
    expect(ResortTimeline.delayMs(3), 90);
    expect(ResortTimeline.delayMs(7), 210);
    expect(ResortTimeline.delayMs(12), 210);
  });

  testWidgets(
    'Reduce Motion: rows jump to their slots, hidden rows crossfade',
    (tester) async {
      await tester.pumpWidget(_list({'a', 'b', 'c', 'd'}, reduce: true));
      final y0 = _y(tester, 'a');
      await tester.pumpWidget(_list({'c', 'd'}, reduce: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(_y(tester, 'c') - y0, closeTo(0, 0.5));
      expect(_opacity(tester, 'a'), lessThan(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_opacity(tester, 'a'), lessThan(0.01));
    },
  );

  testWidgets('hidden rows take no taps and no semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_list({'c', 'd'}));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.bySemanticsLabel('a'), findsNothing);
    expect(find.bySemanticsLabel('c'), findsOneWidget);
    handle.dispose();
  });
}
