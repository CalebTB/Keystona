import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/widgets/tasks_tab/task_snooze_picker.dart';
import 'package:keystona/features/maintenance/widgets/tasks_tab/task_swipe_row.dart';

const _rowKey = Key('row');

Future<void> _pump(
  WidgetTester tester, {
  required Future<void> Function() onDone,
  required VoidCallback onSnooze,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: TaskSwipeRow(
              onDone: onDone,
              onSnooze: onSnooze,
              child: const SizedBox(
                key: _rowKey,
                width: double.infinity,
                height: 72,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('swipe right past the line: lime Done, flies off, then onDone', (
    tester,
  ) async {
    var done = 0;
    await _pump(tester, onDone: () async => done++, onSnooze: () {});
    final start = tester.getTopLeft(find.byKey(_rowKey)).dx;

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_rowKey)),
    );
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(120, 0));
    await tester.pump();
    expect(find.text('Done'), findsOneWidget, reason: 'lime label is shown');
    expect(
      tester.getTopLeft(find.byKey(_rowKey)).dx,
      closeTo(start + 150, 1),
      reason: 'the row follows the finger',
    );
    await gesture.up();
    await tester.pump();
    expect(done, 0, reason: 'the write waits for the fly-off and the fold');
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('swipe left past the line: springs back and opens the picker', (
    tester,
  ) async {
    var snoozed = 0;
    await _pump(tester, onDone: () async {}, onSnooze: () => snoozed++);
    final start = tester.getTopLeft(find.byKey(_rowKey)).dx;

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_rowKey)),
    );
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-90, 0));
    await tester.pump();
    expect(find.text('Snooze'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(snoozed, 1);
    expect(
      tester.getTopLeft(find.byKey(_rowKey)).dx,
      closeTo(start, 0.5),
      reason: 'the row is back at rest',
    );
  });

  testWidgets('a short swipe does nothing and springs back', (tester) async {
    var calls = 0;
    await _pump(tester, onDone: () async => calls++, onSnooze: () => calls++);
    final start = tester.getTopLeft(find.byKey(_rowKey)).dx;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_rowKey)),
    );
    await gesture.moveBy(const Offset(40, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(tester.getTopLeft(find.byKey(_rowKey)).dx, closeTo(start, 0.5));
  });

  test('snooze picker: tomorrow, the coming Saturday, the coming Monday', () {
    // Wednesday, Oct 21 2026.
    final options = TaskSnoozePicker.options(DateTime(2026, 10, 21));
    expect(options.map((o) => o.label), [
      'Tomorrow',
      'This weekend',
      'Next week',
    ]);
    expect(options[0].date, DateTime(2026, 10, 22));
    expect(options[1].date, DateTime(2026, 10, 24));
    expect(options[2].date, DateTime(2026, 10, 26));
    // On a Saturday "this weekend" is the next one.
    final sat = TaskSnoozePicker.options(DateTime(2026, 10, 24));
    expect(sat[1].date, DateTime(2026, 10, 31));
  });
}
