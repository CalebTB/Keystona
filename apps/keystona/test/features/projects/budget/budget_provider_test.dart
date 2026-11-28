import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/features/projects/providers/budget_data.dart';
import 'package:keystona/features/projects/providers/budget_expense_draft.dart';
import 'package:keystona/features/projects/providers/project_budget_provider.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';

import '../../../support/fake_projects_repositories.dart';
import 'budget_harness.dart';

ProviderContainer _container(FakeProjectBudgetRepository repo) {
  final projects = FakeProjectsRepository(projects: [testProject()]);
  final container = ProviderContainer(
    retry: noAutomaticRetry,
    overrides: [
      projectBudgetRepositoryProvider.overrideWithValue(repo),
      projectsRepositoryProvider.overrideWithValue(projects),
      projectPhasesRepositoryProvider.overrideWithValue(
        FakeProjectPhasesRepository(phases: bathPhases()),
      ),
    ],
  );
  addTearDown(container.dispose);
  // The provider auto-disposes; hold it open for the test.
  container.listen(projectBudgetProvider(kProjectId), (_, _) {});
  return container;
}

Future<BudgetData> _load(ProviderContainer c) =>
    c.read(projectBudgetProvider(kProjectId).future);

ProjectBudget _notifier(ProviderContainer c) =>
    c.read(projectBudgetProvider(kProjectId).notifier);

BudgetData _now(ProviderContainer c) =>
    c.read(projectBudgetProvider(kProjectId)).value!;

ExpenseDraft _draft({String? vendor, double amount = 50, bool paid = true}) =>
    ExpenseDraft(
      name: 'Caulk',
      category: 'materials',
      amount: amount,
      purchasedOn: DateTime(2026, 10, 5),
      vendor: vendor,
      isPaid: paid,
    );

void main() {
  test('loads the project, lines, plans and phases', () async {
    final c = _container(bathBudget());
    final data = await _load(c);
    expect(data.project.name, 'Bath renovation');
    expect(data.summary.spent, 8420);
    expect(data.summary.notPaid, 520);
    expect(data.phases, hasLength(2));
    expect(data.categories, hasLength(5));
  });

  test('an added line never replaces a seeded one: \$7,000 more is \$15,420', () async {
    // Regression: seeded lines were `item-N`, the same ids the fake
    // repository mints, so the first added line swallowed "Demo crew" and
    // the total read $14,220.
    final c = _container(bathBudget());
    await _load(c);
    await _notifier(c).addExpense(_draft(amount: 7000));
    final data = _now(c);
    expect(data.summary.spent, 15420);
    expect(data.summary.itemCount, 14);
    expect(data.line('labor')!.spent, 4200);
    expect(data.line('materials')!.spent, 9180);
  });

  test('a missing project is an error the screen can name', () async {
    final c = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        projectBudgetRepositoryProvider.overrideWithValue(bathBudget()),
        projectsRepositoryProvider
            .overrideWithValue(FakeProjectsRepository(projects: [])),
        projectPhasesRepositoryProvider
            .overrideWithValue(FakeProjectPhasesRepository()),
      ],
    );
    addTearDown(c.dispose);
    c.listen(projectBudgetProvider(kProjectId), (_, _) {});
    await expectLater(
      c.read(projectBudgetProvider(kProjectId).future),
      throwsA(isA<BudgetProjectMissing>()),
    );
  });

  test('add: the line joins the state and a store trip is made', () async {
    final repo = bathBudget();
    final c = _container(repo);
    await _load(c);
    final saved = await _notifier(c).addExpense(_draft(vendor: 'Ace Supply'));
    expect(saved.trip?.vendor, 'Ace Supply');
    expect(saved.item.tripId, saved.trip!.id);
    expect(_now(c).summary.spent, 8470);
    expect(_now(c).trips, hasLength(1));
    expect(repo.itemRows.where((i) => i.name == 'Caulk'), hasLength(1));
  });

  test('add with a receipt saves it on the trip', () async {
    final repo = bathBudget();
    final c = _container(repo);
    await _load(c);
    final saved = await _notifier(c)
        .addExpense(_draft(vendor: 'Ace Supply'), receiptDocumentId: 'doc-9');
    expect(saved.trip!.receiptDocumentId, 'doc-9');
    expect(_now(c).tripsWithReceipt, 1);
  });

  test('add without a store keeps the receipt on the line', () async {
    final c = _container(bathBudget());
    await _load(c);
    final saved =
        await _notifier(c).addExpense(_draft(), receiptDocumentId: 'doc-9');
    expect(saved.trip, isNull);
    expect(saved.item.receiptDocumentId, 'doc-9');
  });

  test('a return is stored negative and lowers the spent total', () async {
    final c = _container(bathBudget());
    await _load(c);
    final draft = ExpenseDraft(
      name: 'Returned tile',
      category: 'materials',
      amount: 100,
      purchasedOn: DateTime(2026, 10, 5),
      isReturn: true,
    );
    final saved = await _notifier(c).addExpense(draft);
    expect(saved.item.actualCost, -100);
    expect(_now(c).summary.spent, 8320);
  });

  test('edit replaces the line (and can change its category)', () async {
    final repo = bathBudget();
    final c = _container(repo);
    final data = await _load(c);
    final toilet = data.items.firstWhere((i) => i.name == 'Toilet');
    final draft = ExpenseDraft(
      name: 'Toilet (comfort height)',
      category: 'fixtures',
      amount: 350,
      purchasedOn: DateTime(2026, 10, 1),
      isPaid: false,
    );
    await _notifier(c).updateExpense(toilet, draft);
    final after = _now(c);
    expect(after.items.where((i) => i.id == toilet.id), hasLength(1));
    expect(after.items.firstWhere((i) => i.id == toilet.id).name,
        'Toilet (comfort height)');
    expect(after.summary.spent, 8460);
    expect(after.summary.notPaid, 870);
  });

  test('delete is optimistic, Undo restores the line', () async {
    final repo = bathBudget();
    final c = _container(repo);
    final data = await _load(c);
    final toilet = data.items.firstWhere((i) => i.name == 'Toilet');
    final pending = _notifier(c).deleteExpense(toilet);
    // Gone before the write finishes.
    expect(_now(c).items.any((i) => i.id == toilet.id), isFalse);
    await pending;
    expect(repo.itemRows.firstWhere((i) => i.id == toilet.id).deletedAt,
        isNotNull);
    await _notifier(c).restoreExpense(toilet);
    expect(_now(c).items.any((i) => i.id == toilet.id), isTrue);
    expect(repo.itemRows.firstWhere((i) => i.id == toilet.id).deletedAt, isNull);
    expect(_now(c).summary.spent, 8420);
  });

  test('a failed delete puts the line back and says so', () async {
    final repo = bathBudget();
    final c = _container(repo);
    final data = await _load(c);
    final toilet = data.items.firstWhere((i) => i.name == 'Toilet');
    repo.failWith = Exception('offline');
    await expectLater(_notifier(c).deleteExpense(toilet), throwsException);
    expect(_now(c).items.any((i) => i.id == toilet.id), isTrue);
  });

  test('move budget: planned money moves at once; Undo moves it back', () async {
    final repo = bathBudget();
    final c = _container(repo);
    await _load(c);
    final pending =
        _notifier(c).moveBudget(from: 'contingency', to: 'fixtures', amount: 620);
    expect(_now(c).line('fixtures')!.planned, 1620);
    expect(_now(c).line('contingency')!.planned, 880);
    await pending;
    expect(repo.moves, [('contingency', 'fixtures', 620.0)]);
    expect(_now(c).line('fixtures')!.isOver, isFalse);

    await _notifier(c)
        .moveBudget(from: 'fixtures', to: 'contingency', amount: 620);
    expect(repo.moves.last, ('fixtures', 'contingency', 620.0));
    expect(_now(c).line('fixtures')!.planned, 1000);
    expect(_now(c).line('contingency')!.planned, 1500);
  });

  test('a move the database refuses is rolled back', () async {
    final repo = bathBudget();
    final c = _container(repo);
    await _load(c);
    await expectLater(
      _notifier(c)
          .moveBudget(from: 'contingency', to: 'fixtures', amount: 5000),
      throwsException,
    );
    expect(_now(c).line('contingency')!.planned, 1500);
    expect(_now(c).line('fixtures')!.planned, 1000);
    expect(repo.moves, isEmpty);
  });

  test('edit budget saves the changed categories and the total', () async {
    final repo = bathBudget();
    final c = _container(repo);
    await _load(c);
    await _notifier(c).saveBudget(total: 16000, planned: {'fixtures': 1500});
    final after = await _load(c);
    expect(after.line('fixtures')!.planned, 1500);
    expect(after.summary.total, 16000);
  });
}
