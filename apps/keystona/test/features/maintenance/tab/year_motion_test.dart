import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/screens/tasks_all_year_screen.dart';
import 'package:keystona/features/maintenance/widgets/year/year_chart_column.dart';

import '../../../support/motion_harness.dart';
import 'tasks_test_support.dart';

Future<void> _load(WidgetTester tester) async {
  phoneSurface(tester);
  final repo = FakeMaintenanceTasksRepository([
    ...kitTasks(),
    task(
      'furnace',
      'Replace furnace filter',
      due: day(4, 3, 2027),
      system: 'Furnace',
      category: 'HVAC',
    ),
    task(
      'heater',
      'Check water heater anode',
      due: day(11, 14),
      system: 'Water heater',
      category: 'Plumbing',
    ),
  ]);
  await tester.pumpWidget(
    RoutedApp(
      home: const TasksAllYearScreen(),
      overrides: tasksOverrides(repo),
    ),
  );
  await tester.pump();
}

/// Painted bar height of column [i] (follows the scaleY of the entrance).
double _barHeight(WidgetTester tester, int i) {
  final bar = find.descendant(
    of: find.byType(YearChartColumn).at(i),
    matching: find.byType(AnimatedContainer),
  );
  return tester.getBottomLeft(bar).dy - tester.getTopLeft(bar).dy;
}

void main() {
  testWidgets('C8: twelve bars rise one after another from one controller', (
    tester,
  ) async {
    await _load(tester);
    await tester.pump(const Duration(milliseconds: 20));
    expect(_barHeight(tester, 0), closeTo(0, 0.5));
    // 450 ms in: the first bar is well up, the last has not started.
    await tester.pump(const Duration(milliseconds: 430));
    expect(_barHeight(tester, 0), greaterThan(_barHeight(tester, 3)));
    expect(_barHeight(tester, 3), greaterThan(_barHeight(tester, 11)));
    expect(_barHeight(tester, 11), closeTo(0, 0.5));
    await tester.pump(const Duration(seconds: 2));
    expect(_barHeight(tester, 11), greaterThan(0));
    expect(_barHeight(tester, 0), greaterThan(0));
  });

  testWidgets('C8: a later month slides in from the right, ticking once', (
    tester,
  ) async {
    final haptics = recordHaptics();
    await _load(tester);
    await settle(tester);
    await tester.tap(find.byType(YearChartColumn).at(3));
    await tester.pump(); // the slide starts on this frame
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('January 2027'), findsOneWidget);
    // Mid-slide: October is leaving to the left, January coming from the right.
    final october = tester.getTopLeft(find.text('October 2026')).dx;
    final january = tester.getTopLeft(find.text('January 2027')).dx;
    expect(october, lessThan(16));
    expect(january, greaterThan(october));
    expect(january, greaterThan(16));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('October 2026'), findsNothing);
    expect(find.text('January 2027'), findsOneWidget);
    expect(haptics.played, hasLength(1));
  });

  testWidgets('C8: an earlier month slides in from the left', (tester) async {
    await _load(tester);
    await settle(tester);
    await tester.tap(find.byType(YearChartColumn).at(3));
    await settle(tester);
    await tester.tap(find.byType(YearChartColumn).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('November 2026'), findsOneWidget);
    final november = tester.getTopLeft(find.text('November 2026')).dx;
    final january = tester.getTopLeft(find.text('January 2027')).dx;
    expect(november, lessThan(16));
    expect(january, greaterThan(november));
    expect(january, greaterThan(16));
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('C8: dragging moves the list 1:1; a short drag snaps back', (
    tester,
  ) async {
    await _load(tester);
    await settle(tester);
    final before = tester.getTopLeft(find.text('October 2026')).dx;
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('October 2026')),
    );
    await gesture.moveBy(const Offset(-20, 0)); // past the touch slop
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('October 2026')).dx,
      closeTo(before - 60, 1),
    );
    expect(find.text('November 2026'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300)); // let the speed die
    await gesture.up();
    await settle(tester);
    expect(find.text('November 2026'), findsNothing);
    expect(tester.getTopLeft(find.text('October 2026')).dx, closeTo(before, 1));
  });

  testWidgets('C8: a long drag commits and the chart follows', (tester) async {
    await _load(tester);
    await settle(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('October 2026')),
    );
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-200, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await settle(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('SWIPE FOR OCTOBER OR DECEMBER'), findsOneWidget);
  });

  testWidgets('C8: an empty month says so', (tester) async {
    await _load(tester);
    await settle(tester);
    await tester.tap(find.byType(YearChartColumn).at(2));
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Nothing due this month.'), findsOneWidget);
  });

  testWidgets('D1: pick a system, bars re-count, list jumps, x grows back', (
    tester,
  ) async {
    await _load(tester);
    await settle(tester);
    final all = _barHeight(tester, 0);
    expect(all, greaterThan(0));

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'fur');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Furnace'), findsOneWidget);
    expect(find.text('1 task'), findsOneWidget);
    expect(find.text('Water heater'), findsNothing);

    await tester.tap(find.text('Furnace'));
    await tester.pump(const Duration(milliseconds: 50));
    // Counts re-count one after another: the last bar is still on its way.
    await settle(tester);
    expect(find.text('FURNACE · 1 TASK THIS YEAR'), findsOneWidget);
    expect(find.text('April 2027'), findsOneWidget);
    expect(find.text('Replace furnace filter'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await settle(tester);
    expect(find.textContaining('NEXT 12 MONTHS'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await settle(tester); // the bars finish growing back
    expect(_barHeight(tester, 0), closeTo(all, 0.5));
  });

  testWidgets('D1: tapping the field lists every system with All systems', (
    tester,
  ) async {
    await _load(tester);
    await settle(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Furnace'), findsOneWidget);
    expect(find.text('Water heater'), findsOneWidget);
    expect(find.text('All systems'), findsOneWidget);
    await tester.tap(find.text('All systems'));
    await settle(tester);
    expect(find.textContaining('NEXT 12 MONTHS'), findsOneWidget);
  });
}
