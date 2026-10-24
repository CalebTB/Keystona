import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../models/project_budget_item.dart';
import '../widgets/budget/expense/budget_expense_form.dart';

/// The expense form as a full screen: `/projects/:projectId/budget/expense/new`
/// (new), `budget/create` and `budget/:itemId/edit` (edit, with
/// [existingItem]). Inside the budget screens the same form opens as a sheet
/// (`BudgetExpenseSheet`).
class BudgetItemFormScreen extends StatelessWidget {
  const BudgetItemFormScreen({
    super.key,
    required this.projectId,
    this.existingItem,
    this.defaultCategory,
  });

  final String projectId;
  final ProjectBudgetItem? existingItem;
  final String? defaultCategory;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        AppRoutes.projectBudget.replaceFirst(':projectId', projectId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.aurora.contentMaxWidth),
            child: BudgetExpenseForm(
              projectId: projectId,
              existing: existingItem,
              defaultCategory: defaultCategory,
              onClose: () => _close(context),
            ),
          ),
        ),
      ),
    );
  }
}
