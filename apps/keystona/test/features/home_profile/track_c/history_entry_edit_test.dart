import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/features/home_profile/models/item_ref.dart';
import 'package:keystona/features/home_profile/models/item_service_entry.dart';
import 'package:keystona/features/home_profile/screens/appliance_detail_screen.dart';
import 'package:keystona/features/home_profile/widgets/service/log_service_body.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_history_timeline.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_timeline_row.dart';

import '../../../support/responsive_harness.dart';
import '../support/fake_item_service_log_repository.dart';
import 'c_support.dart';

const Size tall = Size(390, 3200);

const hoses = 'Replaced the inlet hoses';

final entry = ItemServiceEntry(
  id: 'h',
  item: const ItemRef.appliance('wa'),
  kind: ServiceKind.repair,
  serviceDate: DateTime(2025, 6, 10),
  title: hoses,
  provider: 'Did it myself',
  cost: 34,
);

/// Opens the washer's detail (it has a derived "Bought" row too) pushed from
/// a first page, so the test can close the screen while the Undo is up.
Future<GoRouter> openPushed(
  WidgetTester tester,
  FakeItemServiceLogRepository log,
) async {
  tester.view.physicalSize = tall;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/detail'),
            child: const Text('first page'),
          ),
        ),
      ),
      GoRoute(
        path: '/detail',
        builder: (_, _) => const ApplianceDetailScreen(applianceId: 'wa'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: cOverrides(log: log),
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.tap(find.text('first page'));
  // The route slides in first; the screen's data loads after that.
  await settle(tester);
  await settle(tester);
  return router;
}

void main() {
  testWidgets('tapping a logged entry opens the sheet on that entry', (
    tester,
  ) async {
    await openPushed(tester, FakeItemServiceLogRepository([entry]));
    await tester.tap(find.text(hoses));
    await settle(tester);
    expect(find.byType(LogServiceBody), findsOneWidget);
    expect(find.text('Edit this entry'), findsOneWidget);
    expect(find.widgetWithText(TextField, hoses), findsOneWidget);
  });

  testWidgets('the derived "Bought" row is not tappable', (tester) async {
    await openPushed(tester, FakeItemServiceLogRepository([entry]));
    expect(find.text('Bought'), findsOneWidget);
    await tester.tap(find.text('Bought'));
    await settle(tester);
    expect(find.byType(LogServiceBody), findsNothing);
  });

  testWidgets('a new log sheet has no Remove button', (tester) async {
    await openPushed(tester, FakeItemServiceLogRepository([entry]));
    await tester.tap(find.text('Log a repair or service'));
    await settle(tester);
    expect(find.byType(LogServiceBody), findsOneWidget);
    expect(find.text('Remove this entry'), findsNothing);
  });

  testWidgets('Remove deletes the entry, closes the sheet and offers Undo', (
    tester,
  ) async {
    final log = FakeItemServiceLogRepository([entry]);
    await openPushed(tester, log);
    await tester.tap(find.text(hoses));
    await settle(tester);
    final remove = find.text('Remove this entry');
    await tester.ensureVisible(remove);
    await tester.pump(const Duration(milliseconds: 300));
    final saveBox = tester.getRect(find.text('Save'));
    final removeBox = tester.getRect(remove);
    expect(removeBox.top, greaterThan(saveBox.bottom));
    expect(removeBox.center.dx, closeTo(saveBox.center.dx, 1));
    await tester.tap(remove);
    await settle(tester);
    expect(log.calls, contains('delete:h'));
    expect(find.byType(LogServiceBody), findsNothing);
    // The screen is still there, minus the row.
    expect(find.text(hoses), findsNothing);
    expect(find.text('Entry removed.'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('Undo puts the entry back under its old id', (tester) async {
    final log = FakeItemServiceLogRepository([entry]);
    await openPushed(tester, log);
    await tester.tap(find.text(hoses));
    await settle(tester);
    await tester.ensureVisible(find.text('Remove this entry'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Remove this entry'));
    await settle(tester);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(log.calls, contains('reinsert:h'));
    expect(log.entries.single.id, 'h');
    expect(find.text(hoses), findsOneWidget);
  });

  testWidgets('Undo still works after the screen is gone', (tester) async {
    final log = FakeItemServiceLogRepository([entry]);
    final router = await openPushed(tester, log);
    await tester.tap(find.text(hoses));
    await settle(tester);
    await tester.ensureVisible(find.text('Remove this entry'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Remove this entry'));
    await settle(tester);
    router.pop();
    await settle(tester);
    expect(find.byType(ApplianceDetailScreen), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(log.entries.map((e) => e.id), ['h']);
    // Back on the screen the row is there again, from the database.
    router.push('/detail');
    await settle(tester);
    await settle(tester);
    expect(find.text(hoses), findsOneWidget);
  });

  testWidgets('a failed Remove keeps the sheet open with an error', (
    tester,
  ) async {
    final log = FakeItemServiceLogRepository([entry]);
    await openPushed(tester, log);
    await tester.tap(find.text(hoses));
    await settle(tester);
    log.failWrites = StateError('x');
    await tester.ensureVisible(find.text('Remove this entry'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Remove this entry'));
    await settle(tester);
    expect(find.byType(LogServiceBody), findsOneWidget);
    expect(find.text("Couldn't remove that entry. Try again."), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  group('ItemHistoryTimeline', () {
    const rows = [
      ItemTimelineRow(dateLabel: 'JUN 2025', title: 'Logged', entryId: 'x'),
      ItemTimelineRow(dateLabel: 'DEC 2023', title: 'Bought', hollow: true),
    ];

    testWidgets('only rows with an entry id call onEntryTap', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ItemHistoryTimeline(rows: rows, onEntryTap: tapped.add),
          ),
        ),
      );
      await tester.tap(find.text('Bought'));
      await tester.tap(find.text('Logged'));
      expect(tapped, ['x']);
    });

    testWidgets('without a handler nothing is tappable', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ItemHistoryTimeline(rows: rows)),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(ItemHistoryTimeline),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
    });

    testResponsive(
      'a tappable timeline does not overflow',
      () => Scaffold(
        body: SingleChildScrollView(
          child: ItemHistoryTimeline(rows: rows, onEntryTap: (_) {}),
        ),
      ),
    );
  });
}
