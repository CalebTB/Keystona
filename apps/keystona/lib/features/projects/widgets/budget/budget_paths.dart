import '../../../../core/router/app_router.dart';

/// Concrete budget paths for `context.push` / `context.go`.
abstract final class BudgetPaths {
  static String overview(String projectId) =>
      AppRoutes.projectBudget.replaceFirst(':projectId', projectId);

  static String category(String projectId, String category) => AppRoutes
      .projectBudgetCategory
      .replaceFirst(':projectId', projectId)
      .replaceFirst(':category', category);

  static String newExpense(String projectId) =>
      AppRoutes.projectExpenseNew.replaceFirst(':projectId', projectId);

  static String project(String projectId) =>
      AppRoutes.projectDetail.replaceFirst(':projectId', projectId);
}
