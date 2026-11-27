import 'package:flutter/cupertino.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../budget_copy.dart';
import '../../providers/project_budget_provider.dart';

/// The error body of a budget screen: "Try again" for a load failure, a
/// plain note when the project itself is gone.
class BudgetErrorBody extends StatelessWidget {
  const BudgetErrorBody({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error is BudgetProjectMissing) {
      return const ErrorView(
        title: BudgetCopy.loadFailedTitle,
        message: BudgetCopy.projectMissing,
      );
    }
    return ErrorView(
      title: BudgetCopy.loadFailedTitle,
      message: BudgetCopy.loadFailed,
      onRetry: onRetry,
    );
  }
}

/// The empty body: nothing planned and nothing bought yet.
class BudgetEmptyBody extends StatelessWidget {
  const BudgetEmptyBody({
    super.key,
    required this.onAddExpense,
    required this.onSetAside,
  });

  final VoidCallback onAddExpense;
  final VoidCallback onSetAside;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: CupertinoIcons.money_dollar_circle,
      title: BudgetCopy.emptyTitle,
      subtitle: BudgetCopy.emptyBody,
      actionLabel: BudgetCopy.addAnExpense,
      onAction: onAddExpense,
      secondaryLabel: BudgetCopy.setAsideMoney,
      onSecondary: onSetAside,
    );
  }
}
