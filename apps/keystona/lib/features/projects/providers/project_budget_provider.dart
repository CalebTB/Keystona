import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../models/project_budget_item.dart';

part 'project_budget_provider.g.dart';

const _kColumns =
    'id, project_id, user_id, name, category, estimated_cost, actual_cost, '
    'is_paid, vendor, receipt_document_id, phase_id, created_at, updated_at, '
    'deleted_at';

/// Manages budget line items for a single project.
@riverpod
class ProjectBudgetNotifier extends _$ProjectBudgetNotifier {
  @override
  Future<List<ProjectBudgetItem>> build(String projectId) => _fetch();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  /// Creates a new budget line item. Returns the new item's ID.
  Future<String> createItem(Map<String, dynamic> data) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final inserted = await SupabaseService.client
        .from('project_budget_items')
        .insert({
          ...data,
          'project_id': projectId,
          'user_id': user.id,
        })
        .select('id')
        .single();

    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);

    // Note: projectDetailProvider is in #52 — invalidation happens post-merge.

    return inserted['id'] as String;
  }

  /// Updates a budget line item by [id].
  Future<void> updateItem(String id, Map<String, dynamic> data) async {
    await SupabaseService.client
        .from('project_budget_items')
        .update(data)
        .eq('id', id);

    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);

    // projectDetailProvider invalidated post-merge with #52.
  }

  /// Soft-deletes a budget line item by [id].
  Future<void> deleteItem(String id) async {
    await SupabaseService.client
        .from('project_budget_items')
        .update({'deleted_at': DateTime.now().toIso8601String()})
        .eq('id', id);

    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);

    // projectDetailProvider invalidated post-merge with #52.
  }

  // ── Summary RPC ───────────────────────────────────────────────────────────

  /// Fetches the budget summary from the `get_project_budget_summary` RPC.
  Future<BudgetSummary> fetchSummary() async {
    try {
      final result = await SupabaseService.client.rpc(
        'get_project_budget_summary',
        params: {'p_project_id': projectId},
      );
      if (result == null) return BudgetSummary.empty();
      return BudgetSummary.fromRpc(result as Map<String, dynamic>);
    } catch (_) {
      return BudgetSummary.empty();
    }
  }

  // ── Private fetch ─────────────────────────────────────────────────────────

  Future<List<ProjectBudgetItem>> _fetch() async {
    final rows = await SupabaseService.client
        .from('project_budget_items')
        .select(_kColumns)
        .eq('project_id', projectId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(ProjectBudgetItem.fromJson)
        .toList();
  }
}

/// Provider for the budget summary of a project.
/// Uses [FutureProvider] so it can be watched directly in the summary header.
@riverpod
Future<BudgetSummary> projectBudgetSummary(
    Ref ref, String projectId) async {
  // Watch the items list so summary re-fetches when items change.
  ref.watch(projectBudgetProvider(projectId));
  return ref
      .read(projectBudgetProvider(projectId).notifier)
      .fetchSummary();
}
