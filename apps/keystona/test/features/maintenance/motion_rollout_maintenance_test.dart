import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_flash.dart';
import 'package:keystona/core/widgets/aurora/aurora_row_transition.dart';
import 'package:keystona/core/widgets/aurora/aurora_text_field.dart';
import 'package:keystona/features/maintenance/models/maintenance_task.dart';
import 'package:keystona/features/maintenance/models/reminder_item.dart';
import 'package:keystona/features/maintenance/providers/reminders_providers.dart';
import 'package:keystona/features/maintenance/providers/task_detail_provider.dart';
import 'package:keystona/features/maintenance/reminders_copy.dart';
import 'package:keystona/features/maintenance/screens/home_reminders_screen.dart';
import 'package:keystona/features/maintenance/screens/task_history_screen.dart';
import 'package:keystona/features/maintenance/widgets/log/task_log_skeleton.dart';

import 'detail/task_detail_test_support.dart' hide pumpRouted;
import 'form_reminders/form_reminders_support.dart';

/// Rollout track 4: B9 swipe to delete and B4 saved-row lead on reminders,
/// B4 on the task history log, C10 on the log form.
void main() {
  group('reminders', () {
    Future<FakeRemindersRepository> open(WidgetTester tester) async {
      final repo = FakeRemindersRepository(kReminders());
      await pumpRouted(
        tester,
        const HomeRemindersScreen(),
        overrides: reminderOverrides(repo),
      );
      await reveal(tester, find.text('Clean the window wells'));
      return repo;
    }

    testWidgets('B9: swiping a reminder left asks, then deletes it', (
      tester,
    ) async {
      final repo = await open(tester);
      final row = find.text('Clean the window wells');
      final before = tester.getTopLeft(row).dx;

      await tester.drag(row, const Offset(-300, 0));
      await settle(tester);
      expect(find.text(RemindersCopy.deleteTitle), findsOneWidget);
      expect(repo.deleted, isEmpty);

      await tester.tap(find.text(RemindersCopy.deleteConfirm).last);
      await settle(tester);
      expect(repo.deleted, ['m1']);
      expect(find.text('Clean the window wells'), findsNothing);
      expect(find.text(RemindersCopy.deleted), findsOneWidget);
      expect(before, greaterThan(0));
    });

    testWidgets('B9: Cancel on the swipe dialog springs the row back', (
      tester,
    ) async {
      final repo = await open(tester);
      final row = find.text('Clean the window wells');
      final home = tester.getTopLeft(row).dx;

      await tester.drag(row, const Offset(-300, 0));
      await settle(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);

      expect(repo.deleted, isEmpty);
      expect(tester.getTopLeft(row).dx, closeTo(home, 1));
    });

    testWidgets('B4: a reminder that arrives grows in and flashes lime', (
      tester,
    ) async {
      final repo = await open(tester);
      final animated = find.byType(AuroraAnimatedRows<ReminderItem>);
      expect(animated, findsOneWidget);
      final settledHeight = tester.getSize(animated).height;

      repo.data = RemindersData(
        addressLine: repo.data.addressLine,
        climateZone: repo.data.climateZone,
        items: [
          ...repo.data.items,
          reminder(
            'm9',
            'Flush the water heater',
            category: 'plumbing',
            origin: TaskOrigin.custom,
          ),
        ],
      );
      ProviderScope.containerOf(
        tester.element(find.byType(HomeRemindersScreen)),
      ).invalidate(remindersProvider);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      // Mid-grow: the list is taller than before but not yet at full height.
      final growing = tester.getSize(animated).height;
      expect(growing, greaterThan(settledHeight));

      // The new reminder is the one that flashes.
      expect(
        tester.widget<AuroraAnimatedRows<ReminderItem>>(animated).flashKey,
        'm9',
      );

      // The lime is painted behind the row: nothing opaque may sit between
      // the flash and the new reminder's text, or the flash never shows.
      final text = find.text('Flush the water heater');
      final covers = find.ancestor(
        of: text,
        matching: find.byWidgetPredicate(
          (w) =>
              (w is ColoredBox && w.color.a == 1) ||
              (w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  ((w.decoration as BoxDecoration).color?.a ?? 0) == 1),
        ),
      );
      final flash = find.ancestor(
        of: text,
        matching: find.byType(AuroraFlash),
      );
      expect(flash, findsOneWidget);
      final opaqueInside = covers.evaluate().where(
        (e) => find
            .descendant(of: flash, matching: find.byWidget(e.widget))
            .evaluate()
            .isNotEmpty,
      );
      expect(opaqueInside, isEmpty);

      await settle(tester);
      expect(find.text('Flush the water heater'), findsOneWidget);
      expect(tester.getSize(animated).height, greaterThan(growing));
    });
  });

  group('history', () {
    testWidgets('B4: an entry logged while the screen is open grows in', (
      t,
    ) async {
      final all = fixtureCompletions();
      final repo = FakeTaskDetailRepository(
        fixtureDetail(completions: all.take(3).toList()),
      );
      usePhone(t);
      await t.pumpWidget(
        ProviderScope(
          overrides: taskOverrides(repo),
          child: const MaterialApp(home: TaskHistoryScreen(taskId: 't1')),
        ),
      );
      await t.pumpAndSettle();
      // At rest on the first load: nothing grows in.
      expect(
        t
            .widgetList<AuroraRowEnterOnce>(find.byType(AuroraRowEnterOnce))
            .where((w) => w.active),
        isEmpty,
      );

      repo.detail = fixtureDetail(completions: all);
      ProviderScope.containerOf(
        t.element(find.byType(TaskHistoryScreen)),
      ).invalidate(taskDetailProvider('t1'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 80));

      final fresh = t
          .widgetList<AuroraRowEnterOnce>(find.byType(AuroraRowEnterOnce))
          .where((w) => w.active)
          .toList();
      expect(fresh, hasLength(1));
      await t.pumpAndSettle();
    });
  });

  group('log form', () {
    testWidgets('C10: skeleton, then it fades over the revealed form', (
      t,
    ) async {
      final gate = Completer<void>();
      final repo = FakeTaskDetailRepository(
        fixtureDetail(task: fixtureTask(due: daysFromToday(10))),
        fetchGate: gate,
      );
      await pumpTasks(t, repo, location: '/maintenance/complete/t1');
      expect(find.byType(TaskLogSkeleton), findsOneWidget);

      gate.complete();
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byType(TaskLogSkeleton), findsOneWidget);
      expect(find.byType(AuroraTextField), findsWidgets);

      await t.pumpAndSettle();
      expect(find.byType(TaskLogSkeleton), findsNothing);
    });
  });
}
