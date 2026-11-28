import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/budget_category.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_phase.dart';
import '../services/project_budget_service.dart';
import 'budget_data.dart';
import 'budget_expense_draft.dart';
import 'budget_expense_writer.dart';
import 'project_budget_repository_provider.dart';
import 'project_detail_data_provider.dart';
import 'project_detail_provider.dart';
import 'project_phases_repository_provider.dart';
import 'projects_provider.dart';
import 'projects_repository_provider.dart';

part 'project_budget_provider.g.dart';

/// The project is gone (deleted elsewhere) or not the signed-in user's.
class BudgetProjectMissing implements Exception {
  const BudgetProjectMissing();
}

/// A project's budget: lines, category plans, store trips and phases.
///
/// Auto-disposed with the screens that watch it. Writes update the state
/// first (never `AsyncLoading`), write after, and roll back when the write
/// fails; the error is rethrown for the UI to show.
@riverpod
class ProjectBudget extends _$ProjectBudget {
  @override
  Future<BudgetData> build(String projectId) => _load();

  Future<BudgetData> _load() async {
    final budget = ref.read(projectBudgetRepositoryProvider);
    final project = await ref
        .read(projectsRepositoryProvider)
        .getProject(projectId);
    if (project == null) throw const BudgetProjectMissing();
    final items = await budget.items(projectId);
    final categories = await budget.categories(projectId);
    final trips = await budget.trips(projectId);
    final phases = await _phases();
    return BudgetData(
      project: project,
      items: items,
      categories: categories,
      trips: trips,
      phases: phases,
    );
  }

  /// Phases are secondary (plan line, phase picker): a failure leaves them out.
  Future<List<ProjectPhase>> _phases() async {
    try {
      final all = await ref
          .read(projectPhasesRepositoryProvider)
          .listPhases(projectId);
      return [
        for (final p in all)
          if (p.deletedAt == null) p,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    } catch (_) {
      return const [];
    }
  }

  /// Pull-to-refresh and retry; the old data stays on screen.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Null once the provider is disposed: a write that finishes after its
  /// screen left must not touch `state` (Riverpod 3.4 throws).
  BudgetData? get _data => ref.mounted ? state.value : null;

  void _set(BudgetData data) {
    if (ref.mounted) state = AsyncData(data);
  }

  /// After any budget write: the Projects list and the project page (its
  /// budget card and the finished screen's money) read budget figures too.
  /// [projectChanged] also reloads the project row (its total moved).
  /// Goes through the container, which outlives this notifier: the lists must
  /// refresh even when the write finishes after the screen left.
  void _tellLists({bool projectChanged = false}) {
    final container = ref.container;
    container.invalidate(projectsProvider);
    if (projectChanged) container.invalidate(projectDetailProvider(projectId));
    container.invalidate(projectDetailDataProvider(projectId));
    container.invalidate(projectDoneDataProvider(projectId));
  }

  // ── Expenses ─────────────────────────────────────────────────────────────

  /// Saves a new line. Returns it with its store trip.
  Future<SavedExpense> addExpense(
    ExpenseDraft draft, {
    String? receiptDocumentId,
  }) async {
    final writer = BudgetExpenseWriter(
      ref.read(projectBudgetRepositoryProvider),
      projectId,
    );
    final saved = await writer.add(draft, receiptDocumentId: receiptDocumentId);
    _apply(saved);
    _tellLists();
    return saved;
  }

  /// Saves changes to a line.
  Future<SavedExpense> updateExpense(
    ProjectBudgetItem existing,
    ExpenseDraft draft, {
    String? receiptDocumentId,
  }) async {
    final writer = BudgetExpenseWriter(
      ref.read(projectBudgetRepositoryProvider),
      projectId,
    );
    final saved = await writer.update(
      existing,
      draft,
      receiptDocumentId: receiptDocumentId,
    );
    _apply(saved, replacing: existing.id);
    _tellLists();
    return saved;
  }

  void _apply(SavedExpense saved, {String? replacing}) {
    final data = _data;
    if (data == null) return;
    final items = [
      for (final i in data.items)
        if (i.id != (replacing ?? saved.item.id)) i,
      saved.item,
    ];
    var next = data.withItems(items);
    final trip = saved.trip;
    if (trip != null) {
      next = next.withTrips([
        for (final t in data.trips)
          if (t.id != trip.id) t,
        trip,
      ]);
    }
    _set(next);
  }

  /// Soft-deletes a line (Undo with [restoreExpense]).
  Future<void> deleteExpense(ProjectBudgetItem item) async {
    final before = _data;
    if (before == null) return;
    _set(
      before.withItems([
        for (final i in before.items)
          if (i.id != item.id) i,
      ]),
    );
    try {
      await ref.read(projectBudgetRepositoryProvider).softDeleteItem(item.id);
      _tellLists();
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  /// Undo of [deleteExpense].
  Future<void> restoreExpense(ProjectBudgetItem item) async {
    final data = _data;
    if (data != null) {
      _set(data.withItems([...data.items, item]));
    }
    try {
      await ref.read(projectBudgetRepositoryProvider).restoreItem(item.id);
      _tellLists();
    } catch (_) {
      if (data != null) _set(data);
      rethrow;
    }
  }

  // ── Moving money ─────────────────────────────────────────────────────────

  /// Moves planned money between two categories. Undo = the same call with
  /// [from] and [to] swapped.
  Future<void> moveBudget({
    required String from,
    required String to,
    required double amount,
  }) async {
    final before = _data;
    if (before == null) return;
    _set(
      before.withCategories(
        _moved(before.categories, from: from, to: to, amount: amount),
      ),
    );
    try {
      final repo = ref.read(projectBudgetRepositoryProvider);
      await repo.moveBudget(projectId, from: from, to: to, amount: amount);
      final fresh = await repo.categories(projectId);
      final current = _data;
      if (current != null) _set(current.withCategories(fresh));
      _tellLists();
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  List<BudgetCategory> _moved(
    List<BudgetCategory> rows, {
    required String from,
    required String to,
    required double amount,
  }) {
    final out = [
      for (final c in rows)
        if (c.category == from)
          c.copyWith(
            plannedAmount: ProjectBudgetService.round2(
              c.plannedAmount - amount,
            ),
          )
        else if (c.category == to)
          c.copyWith(
            plannedAmount: ProjectBudgetService.round2(
              c.plannedAmount + amount,
            ),
          )
        else
          c,
    ];
    if (!out.any((c) => c.category == to)) {
      final now = DateTime.now();
      out.add(
        BudgetCategory(
          id: 'pending-$to',
          projectId: projectId,
          userId: '',
          category: to,
          plannedAmount: amount,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    return out;
  }

  // ── Edit budget ──────────────────────────────────────────────────────────

  /// Saves the total and the money set aside per category.
  /// [planned] lists only the categories that changed.
  Future<void> saveBudget({
    double? total,
    Map<String, double> planned = const {},
  }) async {
    final repo = ref.read(projectBudgetRepositoryProvider);
    final projects = ref.read(projectsRepositoryProvider);
    for (final e in planned.entries) {
      await repo.setCategoryBudget(projectId, e.key, e.value);
    }
    if (total != null) {
      await projects.updateProject(projectId, {'estimated_budget': total});
    }
    if (ref.mounted) {
      ref.invalidateSelf();
      await future;
    }
    _tellLists(projectChanged: total != null);
  }
}

/// The totals and per-category lines of a project's budget.
@riverpod
Future<ProjectBudgetSummary> projectBudgetSummary(
  Ref ref,
  String projectId,
) async => (await ref.watch(projectBudgetProvider(projectId).future)).summary;
