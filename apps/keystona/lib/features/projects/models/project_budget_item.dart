// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_budget_item.freezed.dart';
part 'project_budget_item.g.dart';

/// Budget line item for a project.
@freezed
abstract class ProjectBudgetItem with _$ProjectBudgetItem {
  const factory ProjectBudgetItem({
    required String id,
    required String projectId,
    required String userId,
    required String name,
    required String category,
    @Default(0.0) double estimatedCost,
    @Default(0.0) double actualCost,
    @Default(false) bool isPaid,
    String? vendor,
    String? receiptDocumentId,
    String? phaseId,
    String? notes,

    /// The day it was bought (DATE). Null only for rows read by legacy
    /// selects; use [ProjectBudgetItemX.date].
    DateTime? purchasedOn,

    /// Quantity x [unitPrice] lines (receipt view); null for one-total lines.
    double? quantity,
    String? unit,
    double? unitPrice,

    /// A return. [actualCost] is stored NEGATIVE for returns.
    @Default(false) bool isReturn,

    /// A flat fee (delivery, deposit): never counted as a quantity.
    @Default(false) bool isFee,

    /// Normalized name that ties the same product across trips
    /// (`ProjectBudgetService.itemKeyFor`).
    String? itemKey,

    /// The store trip (`project_trips`) this line belongs to.
    String? tripId,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _ProjectBudgetItem;

  factory ProjectBudgetItem.fromJson(Map<String, dynamic> json) =>
      _$ProjectBudgetItemFromJson(json);
}

extension ProjectBudgetItemX on ProjectBudgetItem {
  /// When the money was spent (purchase day, else the day it was entered).
  DateTime get date => purchasedOn ?? createdAt;

  /// The line's money: actual cost, else the estimate; negative for returns.
  double get amount {
    final v = actualCost != 0 ? actualCost : estimatedCost;
    return isReturn ? -v.abs() : v;
  }
}

// ── Budget summary (legacy, from the old RPC) ──────────────────────────────────────────────

/// Aggregate returned by `get_project_budget_summary`.
class BudgetSummary {
  const BudgetSummary({
    required this.estimatedTotal,
    required this.actualTotal,
    required this.committedTotal,
    required this.remaining,
    required this.categoryBreakdown,
    this.overBudgetCount = 0,
    this.totalItems = 0,
  });

  final double estimatedTotal;
  /// Sum of effectiveCost for paid items only.
  final double actualTotal;
  /// Sum of effectiveCost for ALL items (paid + unpaid) — total exposure.
  final double committedTotal;
  final double remaining;
  final List<BudgetCategoryRow> categoryBreakdown;
  final int overBudgetCount;
  final int totalItems;

  bool get isOverBudget => actualTotal > estimatedTotal && estimatedTotal > 0;

  static BudgetSummary empty() => const BudgetSummary(
        estimatedTotal: 0,
        actualTotal: 0,
        committedTotal: 0,
        remaining: 0,
        categoryBreakdown: [],
      );
}

class BudgetCategoryRow {
  const BudgetCategoryRow({
    required this.category,
    required this.estimated,
    required this.actual,
    this.lineItemCount = 0,
    this.pendingCount = 0,
  });

  final String category;
  final double estimated;
  final double actual;
  final int lineItemCount;
  final int pendingCount;
}

// ── Budget category helpers ───────────────────────────────────────────────

extension BudgetCategoryLabel on String {
  String get budgetCategoryLabel => switch (this) {
        'materials' => 'Materials',
        'labor' => 'Labor',
        'permits' => 'Permits',
        'fixtures' => 'Fixtures',
        'contingency' => 'Contingency',
        'flooring' => 'Flooring',
        'equipment_rental' => 'Equipment Rental',
        'design' => 'Design',
        'other' => 'Other',
        _ => this,
      };
}

abstract final class BudgetCategories {
  static const all = [
    'materials',
    'labor',
    'permits',
    'fixtures',
    'equipment_rental',
    'design',
    'other',
    'contingency',
    'flooring',
  ];

  /// The categories the Aurora kit shows, in kit order (design is hidden).
  static const kit = [
    'labor',
    'materials',
    'fixtures',
    'flooring',
    'permits',
    'equipment_rental',
    'other',
    'contingency',
  ];

  /// Kit wording ("Rentals" for equipment_rental).
  static String kitLabel(String category) => switch (category) {
        'equipment_rental' => 'Rentals',
        _ => category.budgetCategoryLabel,
      };
}
