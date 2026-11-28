import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/dev/dev_switches.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_chip.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/features/projects/providers/budget_expense_draft.dart';
import 'package:keystona/features/projects/providers/project_budget_provider.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_detail_data_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';
import 'package:keystona/features/projects/screens/project_budget_screen.dart';
import 'package:keystona/features/projects/widgets/budget/receipt_fly/budget_receipt_fly.dart';
import 'package:keystona/features/projects/widgets/budget/expense/budget_expense_fields.dart';

import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

const TestViewport _tall = TestViewport('tall phone', Size(390, 2400));

Future<void> _openSheet(
  WidgetTester t, {
  FakeProjectBudgetRepository? repo,
}) async {
  await pumpScreen(
    t,
    () => const ProjectBudgetScreen(projectId: kProjectId),
    viewport: _tall,
    wrap: budgetScope(budget: repo),
  );
  await t.pumpAndSettle();
  await t.tap(find.text('Add an expense'));
  await t.pumpAndSettle();
  expect(find.text('New expense.'), findsOneWidget);
}

bool _on(String text) => find.text(text).evaluate().isNotEmpty;

void main() {
  testWidgets('afterClosed waits for the route animation to be dismissed', (
    t,
  ) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 280),
      value: 1,
    );
    addTearDown(controller.dispose);
    var ran = 0;
    controller.reverse();
    afterClosed(controller, () => ran++);
    await t.pump(const Duration(milliseconds: 100));
    expect(ran, 0, reason: 'the sheet is still sliding out');
    await t.pump(const Duration(milliseconds: 300));
    expect(ran, 1);
    afterClosed(controller, () => ran++);
    expect(ran, 2, reason: 'already closed: runs at once');
    afterClosed(null, () => ran++);
    expect(ran, 3);
  });

  group('Save: arch, Saved, then the sheet closes, then the bar moves', () {
    testWidgets(
      'the sheet stays through "Saved"; the overview and the Undo wait for '
      'the close (findings 23 and Save button)',
      (t) async {
        await _openSheet(t);
        await t.tap(find.text('One total'));
        await t.pump();
        await t.enterText(find.byType(TextField).at(0), 'Vanity top');
        await t.enterText(find.byType(TextField).at(1), '7000');
        await t.pump();
        await t.tap(find.text('Save'));

        final statuses = <SaveStatus>{};
        var heroMovedUnderSheet = false;
        var undoUnderSheet = false;
        var sheetClosedAt = -1;
        var heroMovedAt = -1;
        for (var ms = 0; ms < 3000; ms += 16) {
          await t.pump(const Duration(milliseconds: 16));
          final buttons = find.byType(SaveButton);
          if (buttons.evaluate().isNotEmpty) {
            statuses.add(t.widget<SaveButton>(buttons.first).status);
          }
          final sheet = _on('New expense.');
          final heroMoved = !_on(r'$8,420');
          if (sheet && heroMoved) heroMovedUnderSheet = true;
          if (sheet && _on('Added Vanity top')) undoUnderSheet = true;
          if (!sheet && sheetClosedAt < 0) sheetClosedAt = ms;
          if (heroMoved && heroMovedAt < 0) heroMovedAt = ms;
        }
        expect(
          statuses,
          contains(SaveStatus.saved),
          reason: 'the button shows "Saved" before the sheet goes',
        );
        expect(
          heroMovedUnderSheet,
          isFalse,
          reason: 'the count must not play behind the sheet and scrim',
        );
        expect(undoUnderSheet, isFalse, reason: 'Undo shows once it closed');
        expect(sheetClosedAt, greaterThan(0));
        expect(heroMovedAt, greaterThanOrEqualTo(sheetClosedAt));
        await t.pumpAndSettle();
        expect(_on(r'$8,420'), isFalse, reason: 'the bar and total did grow');
        expect(find.text('Added Vanity top'), findsOneWidget);
      },
    );

    testWidgets('the total card never counts the saved expense twice (24)', (
      t,
    ) async {
      await _openSheet(t);
      await t.tap(find.widgetWithText(FilterPillFace, 'Fixtures'));
      await t.pump();
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Tub');
      await t.enterText(find.byType(TextField).at(1), '7250');
      await t.pump();
      expect(find.text(r'$1,620.00 → $8,870.00'), findsOneWidget);
      await t.tap(find.text('Save'));
      for (var ms = 0; ms < 600; ms += 16) {
        await t.pump(const Duration(milliseconds: 16));
        if (!_on('New expense.')) break;
        expect(
          find.textContaining(r'$16,120.00'),
          findsNothing,
          reason: 'the optimistic add is already in the category total',
        );
        expect(find.text(r'$1,620.00 → $8,870.00'), findsOneWidget);
      }
      await t.pumpAndSettle();
    });

    testWidgets('a failed save: no close, error shown, can retry', (t) async {
      final repo = bathBudget();
      await _openSheet(t, repo: repo);
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Vanity top');
      await t.enterText(find.byType(TextField).at(1), '7000');
      await t.pump();
      final before = repo.itemRows.length;
      ProviderScope.containerOf(
        t.element(find.byType(ProjectBudgetScreen)),
      ).read(devSwitchesProvider.notifier).arm(DevFailure.save, armed: true);
      await t.tap(find.text('Save'));
      await t.pump(const Duration(seconds: 2));
      expect(find.text('New expense.'), findsOneWidget);
      expect(repo.itemRows, hasLength(before));
      expect(find.text(r'$8,420'), findsOneWidget);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('New expense.'), findsNothing);
      expect(repo.itemRows, hasLength(before + 1));
    });

    testWidgets('the Edit budget sheet goes through the same Save', (t) async {
      await pumpScreen(
        t,
        () => const ProjectBudgetScreen(projectId: kProjectId),
        viewport: _tall,
        wrap: budgetScope(),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, '20000');
      await t.pump();
      await t.tap(find.text('Save'));
      final statuses = <SaveStatus>{};
      for (var ms = 0; ms < 1500; ms += 16) {
        await t.pump(const Duration(milliseconds: 16));
        final buttons = find.byType(SaveButton);
        if (buttons.evaluate().isNotEmpty) {
          statuses.add(t.widget<SaveButton>(buttons.first).status);
        }
      }
      expect(statuses, contains(SaveStatus.saved));
      await t.pumpAndSettle();
      expect(find.text('Edit budget.'), findsNothing);
    });
  });

  group('every budget write tells the project page (25)', () {
    ProviderContainer container(
      FakeProjectBudgetRepository repo,
      List<int> builds,
    ) {
      final c = ProviderContainer(
        retry: noAutomaticRetry,
        overrides: [
          projectBudgetRepositoryProvider.overrideWithValue(repo),
          projectsRepositoryProvider.overrideWithValue(
            FakeProjectsRepository(projects: [testProject()]),
          ),
          projectPhasesRepositoryProvider.overrideWithValue(
            FakeProjectPhasesRepository(phases: bathPhases()),
          ),
          projectDetailDataProvider.overrideWith((ref, id) async {
            builds[0]++;
            return ProjectDetailData(project: testProject());
          }),
          projectDoneDataProvider.overrideWith((ref, id) async {
            builds[1]++;
            return ProjectDoneData(project: testProject());
          }),
        ],
      );
      addTearDown(c.dispose);
      c.listen(projectBudgetProvider(kProjectId), (_, _) {});
      c.listen(projectDetailDataProvider(kProjectId), (_, _) {});
      c.listen(projectDoneDataProvider(kProjectId), (_, _) {});
      return c;
    }

    Future<void> expectReloads(
      ProviderContainer c,
      List<int> builds,
      Future<void> Function(ProjectBudget n) write,
    ) async {
      await c.read(projectBudgetProvider(kProjectId).future);
      await c.read(projectDetailDataProvider(kProjectId).future);
      await c.read(projectDoneDataProvider(kProjectId).future);
      final before = [...builds];
      await write(c.read(projectBudgetProvider(kProjectId).notifier));
      await c.read(projectDetailDataProvider(kProjectId).future);
      await c.read(projectDoneDataProvider(kProjectId).future);
      expect(builds[0], before[0] + 1, reason: 'project page reloads');
      expect(builds[1], before[1] + 1, reason: 'finished page reloads');
    }

    final draft = ExpenseDraft(
      name: 'Caulk',
      category: 'materials',
      amount: 50,
      purchasedOn: DateTime(2026, 10, 5),
    );

    test('add', () async {
      final builds = [0, 0];
      final c = container(bathBudget(), builds);
      await expectReloads(c, builds, (n) => n.addExpense(draft));
    });

    test('edit', () async {
      final builds = [0, 0];
      final c = container(bathBudget(), builds);
      final data = await c.read(projectBudgetProvider(kProjectId).future);
      await expectReloads(
        c,
        builds,
        (n) => n.updateExpense(data.items.first, draft),
      );
    });

    test('delete and undo', () async {
      final builds = [0, 0];
      final c = container(bathBudget(), builds);
      final data = await c.read(projectBudgetProvider(kProjectId).future);
      final item = data.items.first;
      await expectReloads(c, builds, (n) => n.deleteExpense(item));
      await expectReloads(c, builds, (n) => n.restoreExpense(item));
    });

    test('edit budget', () async {
      final builds = [0, 0];
      final c = container(bathBudget(), builds);
      await expectReloads(
        c,
        builds,
        (n) => n.saveBudget(total: 20000, planned: const {'labor': 8000}),
      );
    });
  });

  group('the cost segment and the category chips glide (26)', () {
    testWidgets('segment: one ink pill slides to "One total"', (t) async {
      await _openSheet(t);
      final group = find.byType(AuroraGlideGroup<CostMode>);
      expect(group, findsOneWidget);
      final root = t.renderObject(group);
      final start = debugGlidePills(root).single;
      await t.tap(find.text('One total'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final mid = debugGlidePills(root);
      await t.pumpAndSettle();
      final end = debugGlidePills(root).single;
      expect(end.left, greaterThan(start.left));
      expect(mid, hasLength(1));
      expect(
        mid.single.left,
        allOf(greaterThan(start.left), lessThan(end.left)),
        reason: 'mid-glide, not already at the end',
      );
    });

    testWidgets('category chips: the pill moves with a glide or a crossfade', (
      t,
    ) async {
      await _openSheet(t);
      final group = find.byType(AuroraGlideGroup<String>);
      expect(group, findsOneWidget);
      final root = t.renderObject(group);
      await t.tap(find.widgetWithText(FilterPillFace, 'Fixtures'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final mid = debugGlidePills(root);
      await t.pumpAndSettle();
      final end = debugGlidePills(root).single;
      expect(
        mid.length == 2 || mid.single != end,
        isTrue,
        reason: 'the pill is on its way, not already at the new chip',
      );
    });
  });
}
