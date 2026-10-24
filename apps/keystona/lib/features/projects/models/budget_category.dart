// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'budget_category.freezed.dart';
part 'budget_category.g.dart';

/// Money planned for one budget category of a project
/// (`project_budget_categories`; one row per category used).
///
/// The Contingency row is the "cushion" set aside for surprises.
@freezed
abstract class BudgetCategory with _$BudgetCategory {
  const factory BudgetCategory({
    required String id,
    required String projectId,
    required String userId,

    /// A `budget_category` enum value (materials, labor, permits, fixtures,
    /// equipment_rental, design, other, contingency, flooring).
    required String category,
    @Default(0.0) double plannedAmount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BudgetCategory;

  factory BudgetCategory.fromJson(Map<String, dynamic> json) =>
      _$BudgetCategoryFromJson(json);
}
