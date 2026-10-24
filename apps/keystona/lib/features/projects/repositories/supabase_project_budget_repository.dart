import 'dart:typed_data';

import '../models/budget_category.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_trip.dart';
import '../services/project_budget_service.dart';
import '../services/project_plan_service.dart';
import 'project_budget_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectBudgetRepository implements ProjectBudgetRepository {
  SupabaseProjectBudgetRepository(this._ctx);

  final ProjectsContext _ctx;

  @override
  Future<ProjectBudgetSummary> summary(String projectId) async {
    final row = await _ctx.client
        .from('projects')
        .select('estimated_budget')
        .eq('id', projectId)
        .maybeSingle();
    final cats = await categories(projectId);
    final lines = await items(projectId);
    return ProjectBudgetService.summarize(
      total: (row?['estimated_budget'] as num?)?.toDouble(),
      categories: cats,
      items: lines,
    );
  }

  @override
  Future<List<BudgetCategory>> categories(String projectId) async {
    final rows = await _ctx.client
        .from('project_budget_categories')
        .select(ProjectsColumns.budgetCategory)
        .eq('project_id', projectId);
    return ProjectsContext.rows(rows).map(BudgetCategory.fromJson).toList();
  }

  @override
  Future<BudgetCategory> setCategoryBudget(
    String projectId,
    String category,
    double plannedAmount,
  ) async {
    final row = await _ctx.client
        .from('project_budget_categories')
        .upsert({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'category': category,
          'planned_amount': plannedAmount,
        }, onConflict: 'project_id,category')
        .select(ProjectsColumns.budgetCategory)
        .single();
    return BudgetCategory.fromJson(row);
  }

  @override
  Future<List<ProjectBudgetItem>> items(
    String projectId, {
    String? category,
  }) async {
    var query = _ctx.client
        .from('project_budget_items')
        .select(ProjectsColumns.budgetItem)
        .eq('project_id', projectId)
        .isFilter('deleted_at', null);
    if (category != null) query = query.eq('category', category);
    final rows = await query
        .order('purchased_on', ascending: false)
        .order('created_at', ascending: false);
    return ProjectsContext.rows(rows).map(ProjectBudgetItem.fromJson).toList();
  }

  @override
  Future<ProjectBudgetItem> addExpense(
    String projectId, {
    required String name,
    required String category,
    required double amount,
    String? phaseId,
    double? quantity,
    String? unit,
    double? unitPrice,
    bool isReturn = false,
    bool isFee = false,
    String? vendor,
    DateTime? purchasedOn,
    bool isPaid = true,
    String? receiptDocumentId,
    double? estimatedCost,
    String? notes,
    String? tripId,
  }) async {
    final row = await _ctx.client
        .from('project_budget_items')
        .insert(normalizeWrite({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'name': name,
          'category': category,
          'actual_cost': isReturn ? -amount.abs() : amount,
          'estimated_cost': estimatedCost,
          'phase_id': phaseId,
          'quantity': quantity,
          'unit': unit,
          'unit_price': unitPrice,
          'is_return': isReturn,
          'is_fee': isFee,
          'item_key': ProjectBudgetService.itemKeyFor(name),
          'vendor': vendor,
          'purchased_on': purchasedOn ?? ProjectPlanService.dateOnly(DateTime.now()),
          'is_paid': isPaid,
          'receipt_document_id': receiptDocumentId,
          'notes': notes,
          'trip_id': tripId,
        }))
        .select(ProjectsColumns.budgetItem)
        .single();
    await _syncQuietly(projectId);
    return ProjectBudgetItem.fromJson(row);
  }

  static const _protected = {'id', 'user_id', 'project_id'};

  @override
  Future<ProjectBudgetItem> updateExpense(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    final clean = {
      for (final e in data.entries)
        if (!_protected.contains(e.key)) e.key: e.value,
    };
    if (clean['name'] is String) {
      clean['item_key'] = ProjectBudgetService.itemKeyFor(clean['name'] as String);
    }
    final row = await _ctx.client
        .from('project_budget_items')
        .update(normalizeWrite(clean))
        .eq('id', itemId)
        .select(ProjectsColumns.budgetItem)
        .single();
    final item = ProjectBudgetItem.fromJson(row);
    await _syncQuietly(item.projectId);
    return item;
  }

  @override
  Future<void> softDeleteItem(String itemId) async {
    final row = await _ctx.client
        .from('project_budget_items')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', itemId)
        .select('project_id')
        .single();
    await _syncQuietly(row['project_id'] as String);
  }

  @override
  Future<ProjectBudgetItem> restoreItem(String itemId) async {
    final row = await _ctx.client
        .from('project_budget_items')
        .update({'deleted_at': null})
        .eq('id', itemId)
        .select(ProjectsColumns.budgetItem)
        .single();
    final item = ProjectBudgetItem.fromJson(row);
    await _syncQuietly(item.projectId);
    return item;
  }

  @override
  Future<ProjectBudgetItem> attachReceipt(String itemId, String documentId) =>
      updateExpense(itemId, {'receipt_document_id': documentId});

  @override
  Future<List<ProjectTrip>> trips(String projectId) async {
    final rows = await _ctx.client
        .from('project_trips')
        .select(ProjectsColumns.trip)
        .eq('project_id', projectId)
        .order('purchased_on', ascending: false);
    return ProjectsContext.rows(rows).map(ProjectTrip.fromJson).toList();
  }

  @override
  Future<ProjectTrip> tripFor(
    String projectId, {
    required String vendor,
    required DateTime purchasedOn,
  }) async {
    final day = dateOnlyString(purchasedOn);
    final existing = await _ctx.client
        .from('project_trips')
        .select(ProjectsColumns.trip)
        .eq('project_id', projectId)
        .eq('purchased_on', day)
        .eq('vendor', vendor.trim())
        .limit(1)
        .maybeSingle();
    if (existing != null) return ProjectTrip.fromJson(existing);
    final row = await _ctx.client
        .from('project_trips')
        .insert({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'vendor': vendor.trim(),
          'purchased_on': day,
        })
        .select(ProjectsColumns.trip)
        .single();
    return ProjectTrip.fromJson(row);
  }

  @override
  Future<ProjectTrip> setTripReceipt(String tripId, String? documentId) async {
    final row = await _ctx.client
        .from('project_trips')
        .update({'receipt_document_id': documentId})
        .eq('id', tripId)
        .select(ProjectsColumns.trip)
        .single();
    return ProjectTrip.fromJson(row);
  }

  @override
  Future<void> moveBudget(
    String projectId, {
    required String from,
    required String to,
    required double amount,
  }) async {
    await _ctx.client.rpc('move_budget', params: {
      'p_project_id': projectId,
      'p_from': from,
      'p_to': to,
      'p_amount': amount,
    });
  }

  @override
  Future<BoughtBefore?> boughtBefore(String projectId, String name) async {
    final key = ProjectBudgetService.itemKeyFor(name);
    if (key.isEmpty) return null;
    final row = await _ctx.client
        .from('project_budget_items')
        .select('name, unit_price, unit, vendor, purchased_on, quantity')
        .eq('project_id', projectId)
        .eq('item_key', key)
        .eq('is_return', false)
        .isFilter('deleted_at', null)
        .order('purchased_on', ascending: false)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return BoughtBefore(
      name: row['name'] as String,
      unitPrice: (row['unit_price'] as num?)?.toDouble(),
      unit: row['unit'] as String?,
      vendor: row['vendor'] as String?,
      purchasedOn: row['purchased_on'] == null
          ? null
          : DateTime.parse(row['purchased_on'] as String),
      quantity: (row['quantity'] as num?)?.toDouble(),
    );
  }

  @override
  Future<void> syncActualSpent(String projectId) async {
    final rows = await _ctx.client
        .from('project_budget_items')
        .select('estimated_cost, actual_cost, is_return')
        .eq('project_id', projectId)
        .isFilter('deleted_at', null);
    final total = ProjectBudgetService.sum([
      for (final r in ProjectsContext.rows(rows))
        () {
          final actual = (r['actual_cost'] as num?)?.toDouble() ?? 0;
          final v = actual != 0
              ? actual
              : (r['estimated_cost'] as num?)?.toDouble() ?? 0;
          return r['is_return'] == true ? -v.abs() : v;
        }(),
    ]);
    await _ctx.client
        .from('projects')
        .update({'actual_spent': total}).eq('id', projectId);
  }

  Future<void> _syncQuietly(String projectId) async {
    try {
      await syncActualSpent(projectId);
    } catch (_) {
      // note: the list refreshes the figure on the next write.
    }
  }

  @override
  Future<List<ScannedReceiptLine>> scanReceipt(Uint8List imageBytes) =>
      throw UnimplementedError('scanReceipt() implemented by issue #N');
}
