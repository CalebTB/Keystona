import 'package:flutter/widgets.dart';

import '../../../models/project_budget_item.dart';
import '../budget_sheet.dart';
import 'budget_expense_form.dart';

/// Opens the add / edit expense form as a sheet (kit AddExpense).
abstract final class BudgetExpenseSheet {
  static Future<void> show(
    BuildContext context, {
    required String projectId,
    ProjectBudgetItem? existing,
    String? defaultCategory,
  }) {
    return BudgetSheet.show<void>(
      context,
      builder: (sheetContext) => BudgetExpenseForm(
        projectId: projectId,
        existing: existing,
        defaultCategory: defaultCategory,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}
