import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/models/quick_completion.dart';
import 'package:keystona/features/maintenance/providers/maintenance_tasks_provider.dart';
import 'package:keystona/features/maintenance/services/task_error_reporter.dart';
import 'package:keystona/features/maintenance/tasks_copy.dart';
import 'package:keystona/features/maintenance/widgets/actions/task_actions.dart';

import 'tasks_test_support.dart';

void main() {
  final reports = <String>[];
  setUp(() {
    reports.clear();
    TaskErrorReporter.override = (e, st, where) => reports.add(where);
  });
  tearDown(() => TaskErrorReporter.override = null);

  Future<
    ({
      ProviderContainer container,
      FakeMaintenanceTasksRepository repo,
      BuildContext toast,
    })
  >
  pumpWith(WidgetTester tester, {required bool withMessenger}) async {
    final repo = FakeMaintenanceTasksRepository(kitTasks());
    final container = ProviderContainer(overrides: tasksOverrides(repo));
    addTearDown(container.dispose);
    final sub = container.listen(maintenanceTasksProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(maintenanceTasksProvider.future);
    late BuildContext toast;
    final probe = Builder(
      builder: (context) {
        toast = context;
        return const SizedBox();
      },
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        // Without a MaterialApp there is no ScaffoldMessenger or MediaQuery,
        // so showing the Undo snackbar throws.
        child: withMessenger
            ? MaterialApp(home: Scaffold(body: probe))
            : Directionality(textDirection: TextDirection.ltr, child: probe),
      ),
    );
    return (container: container, repo: repo, toast: toast);
  }

  testWidgets('a write that throws reverts the row and shows the error', (
    tester,
  ) async {
    final s = await pumpWith(tester, withMessenger: true);
    final notifier = s.container.read(maintenanceTasksProvider.notifier);
    final before = notifier.taskById('hvac')!;
    final previous = notifier.markDoneLocally('hvac', on: kToday)!;
    s.repo.failWrites = StateError('boom');
    final undo = await TaskActions.commitDone(
      s.toast,
      notifier,
      previous,
      QuickCompletion(completedOn: kToday),
    );
    await tester.pump();
    expect(undo, isNull);
    expect(notifier.taskById('hvac')!.dueDate, before.dueDate);
    expect(find.text(TasksCopy.saveError), findsOneWidget);
    expect(reports, ['commit_done_write']);
  });

  testWidgets('a toast that throws after a good write does not revert it', (
    tester,
  ) async {
    final s = await pumpWith(tester, withMessenger: false);
    final notifier = s.container.read(maintenanceTasksProvider.notifier);
    final before = notifier.taskById('hvac')!;
    final previous = notifier.markDoneLocally('hvac', on: kToday)!;
    final undo = await TaskActions.commitDone(
      s.toast,
      notifier,
      previous,
      QuickCompletion(completedOn: kToday),
    );
    expect(undo, isNotNull, reason: 'the save succeeded');
    expect(s.repo.calls, contains('complete:hvac'));
    expect(
      notifier.taskById('hvac')!.dueDate,
      isNot(before.dueDate),
      reason: 'the row stays rolled forward',
    );
    expect(reports, ['commit_done_toast']);
  });
}
