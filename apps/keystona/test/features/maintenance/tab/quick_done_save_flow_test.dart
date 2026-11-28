import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/maintenance/providers/maintenance_repository_provider.dart';
import 'package:keystona/features/maintenance/providers/maintenance_tasks_provider.dart';
import 'package:keystona/features/maintenance/models/quick_completion.dart';
import 'package:keystona/features/maintenance/screens/maintenance_screen.dart';
import 'package:keystona/features/maintenance/widgets/actions/done/quick_done_body.dart';

import 'tasks_test_support.dart';

class _CountingHome extends HomeNotifier {
  _CountingHome(this.builds);

  final List<int> builds;

  @override
  Future<HomeSnapshot> build() {
    builds.add(builds.length + 1);
    return Completer<HomeSnapshot>().future;
  }
}

SaveStatus _status(WidgetTester tester) =>
    tester.widget<SaveButton>(find.byType(SaveButton)).status;

void main() {
  group('Quick-done Save plays the full save (finding 33)', () {
    testWidgets('shows Saved with the sheet open, then closes after the hold', (
      tester,
    ) async {
      final repo = FakeMaintenanceTasksRepository(kitTasks());
      tallSurface(tester);
      await tester.pumpWidget(
        RoutedApp(
          home: const MaintenanceScreen(),
          overrides: tasksOverrides(repo),
        ),
      );
      await settle(tester);
      await tapAndSettle(
        tester,
        find.bySemanticsLabel(
          'Mark done: ${kitTasks().firstWhere((t) => t.id == 'hvac').name}',
        ),
      );
      expect(find.byType(QuickDoneBody), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // The write is done, "Saved" shows, the sheet has not closed yet.
      expect(repo.completions, hasLength(1));
      expect(_status(tester), SaveStatus.saved);
      expect(find.byType(QuickDoneBody), findsOneWidget);

      await tester.pump(AuroraMotion.saveHold ~/ 2);
      expect(find.byType(QuickDoneBody), findsOneWidget);

      await tester.pump(AuroraMotion.saveHold);
      await settle(tester);
      expect(find.byType(QuickDoneBody), findsNothing);
      // One write only, and the Undo snackbar follows.
      expect(repo.completions, hasLength(1));
      expect(find.text('Replace HVAC air filter done'), findsOneWidget);
    });

    testWidgets('a failed write keeps the sheet open and the task done', (
      tester,
    ) async {
      final repo = FakeMaintenanceTasksRepository(kitTasks())
        ..failWrites = StateError('boom');
      tallSurface(tester);
      await tester.pumpWidget(
        RoutedApp(
          home: const MaintenanceScreen(),
          overrides: tasksOverrides(repo),
        ),
      );
      await settle(tester);
      await tapAndSettle(
        tester,
        find.bySemanticsLabel(
          'Mark done: ${kitTasks().firstWhere((t) => t.id == 'hvac').name}',
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(AuroraMotion.saveHold * 2);

      expect(find.byType(QuickDoneBody), findsOneWidget);
      expect(_status(tester), isNot(SaveStatus.saved));
      expect(repo.completions, isEmpty);
    });
  });

  group('Tasks-side writes refresh Home (finding 34)', () {
    test(
      'a completion from the Tasks tab invalidates the Home provider',
      () async {
        final repo = FakeMaintenanceTasksRepository(kitTasks());
        final builds = <int>[];
        final container = ProviderContainer(
          overrides: [
            maintenanceTasksRepositoryProvider.overrideWithValue(repo),
            homeProvider.overrideWith(() => _CountingHome(builds)),
          ],
        );
        addTearDown(container.dispose);
        container.listen(homeProvider, (_, _) {});
        await container.read(maintenanceTasksProvider.future);
        expect(builds, hasLength(1));

        final notifier = container.read(maintenanceTasksProvider.notifier);
        final previous = notifier.markDoneLocally('hvac', on: kToday)!;
        await notifier.commitDone(
          previous,
          QuickCompletion(completedOn: kToday),
        );
        await Future<void>.delayed(Duration.zero);

        expect(builds, hasLength(2));
      },
    );
  });
}
