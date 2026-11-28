import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/widgets/tasks_tab/task_snooze_picker.dart';

import '../../../support/responsive_harness.dart';

final _today = DateTime(2026, 10, 21);

Widget _opener(ValueChanged<DateTime?> onResult) => Builder(
  builder: (context) => Center(
    child: TextButton(
      onPressed: () async => onResult(
        await TaskSnoozePicker.show(
          context,
          taskName: 'Test smoke detectors',
          today: _today,
        ),
      ),
      child: const Text('open'),
    ),
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('2x2 tiles @ ${viewport.name}, text x$scale', (tester) async {
        await pumpScreen(
          tester,
          () => Scaffold(body: _opener((_) {})),
          viewport: viewport,
          textScale: scale,
        );
        await _open(tester);
        expect(tester.takeException(), isNull);

        Rect tile(String label) => tester.getRect(
          find
              .ancestor(of: find.text(label), matching: find.byType(Container))
              .first,
        );
        final tomorrow = tile('Tomorrow');
        final weekend = tile('This weekend');
        final nextWeek = tile('Next week');
        final pick = tile('Pick a date');

        expect(tomorrow.top, closeTo(weekend.top, 0.5));
        expect(nextWeek.top, closeTo(pick.top, 0.5));
        expect(tomorrow.left, closeTo(nextWeek.left, 0.5));
        expect(weekend.left, closeTo(pick.left, 0.5));
        expect(weekend.left, greaterThan(tomorrow.right - 0.5));
        expect(nextWeek.top, greaterThanOrEqualTo(tomorrow.bottom));
        for (final r in [tomorrow, weekend, nextWeek, pick]) {
          expect(r.height, greaterThanOrEqualTo(44));
        }
        // Subtitle sits between the title and the tiles.
        expect(
          tester.getTopLeft(find.text('Test smoke detectors')).dy,
          lessThan(tomorrow.top),
        );
        expect(find.text('Snooze until…'), findsOneWidget);
        expect(find.text('Wed, Oct 21'), findsNothing);
        expect(find.text('Thu, Oct 22'), findsOneWidget);
        expect(find.text('Sat, Oct 24'), findsOneWidget);
        expect(find.text('Mon, Oct 26'), findsOneWidget);
      });
    }
  }

  testWidgets('tapping a tile returns its date', (tester) async {
    DateTime? result;
    await pumpScreen(
      tester,
      () => Scaffold(body: _opener((d) => result = d)),
      viewport: kViewports[1],
    );
    await _open(tester);
    await tester.tap(find.text('This weekend'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(result, DateTime(2026, 10, 24));
  });

  testWidgets('the sheet hugs its tiles: nothing but padding under them', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      () => Scaffold(body: _opener((_) {})),
      viewport: kViewports[1],
    );
    await _open(tester);
    final pick = tester.getRect(
      find
          .ancestor(
            of: find.text('Pick a date'),
            matching: find.byType(Container),
          )
          .first,
    );
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    // Only the sheet's bottom padding and safe area sit below the last row.
    expect(screen.height - pick.bottom, lessThan(pick.height * 1.5));
  });
}
