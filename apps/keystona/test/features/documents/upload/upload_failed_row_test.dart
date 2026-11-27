import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/documents/widgets/upload/upload_failed_row.dart';

Widget _app({bool reduceMotion = false}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: Scaffold(
        body: Column(
          children: [
            UploadFailedRow(onRetry: () {}),
            const SizedBox(key: Key('below'), height: 40),
          ],
        ),
      ),
    ),
  ),
);

double _top(WidgetTester t) =>
    t.getTopLeft(find.text(UploadFailedRow.reason)).dy;

double _opacity(WidgetTester t) => t
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(UploadFailedRow),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('D10: the row rises from below into place while it fades in', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump(); // post-frame: the animation starts
    final start = _top(tester);
    expect(_opacity(tester), 0);

    await tester.pump(AuroraMotion.row ~/ 2);
    final mid = _top(tester);
    expect(mid, lessThan(start));
    expect(_opacity(tester), inInclusiveRange(0.1, 1));

    await tester.pumpAndSettle();
    final rest = _top(tester);
    expect(start, greaterThan(rest), reason: 'starts below its final place');
    expect(mid, greaterThan(rest));
    expect(_opacity(tester), 1);
    expect(find.text(UploadFailedRow.retryLabel), findsOneWidget);
  });

  testWidgets('D10: the space grows smoothly, nothing below jumps', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    final belowKey = find.byKey(const Key('below'));
    final rest0 = tester.getTopLeft(belowKey).dy;
    await tester.pump();
    var lastGrown = 0.0;
    final first = tester.getSize(find.byType(UploadFailedRow)).height;
    for (var i = 0; i < 25; i++) {
      final grown = tester.getSize(find.byType(UploadFailedRow)).height;
      final moved = tester.getTopLeft(belowKey).dy - rest0;
      expect(moved, closeTo(grown, 0.01), reason: 'below moves with the space');
      expect(grown, greaterThanOrEqualTo(lastGrown));
      lastGrown = grown;
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    final full = tester.getSize(find.byType(UploadFailedRow)).height;
    expect(full, greaterThan(0));
    expect(first, lessThan(full / 2), reason: 'frame 1 opens no full height');
    expect(tester.getTopLeft(belowKey).dy - rest0, closeTo(full, 0.01));
  });

  testWidgets('the row never moves sideways', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pump();
    final startX = tester.getTopLeft(find.text(UploadFailedRow.reason)).dx;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(UploadFailedRow.reason)).dx, startX);
  });

  testWidgets('Reduce Motion: fade only, no travel', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    await tester.pump();
    final start = _top(tester);
    expect(_opacity(tester), 0);
    await tester.pump(AuroraMotion.row ~/ 2);
    expect(_top(tester), start);
    await tester.pumpAndSettle();
    expect(_top(tester), start);
    expect(_opacity(tester), 1);
  });
}
