import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/snackbar_service.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../providers/project_budget_provider.dart';
import '../../providers/project_budget_repository_provider.dart';
import '../../providers/projects_provider.dart';
import '../../../../core/theme/aurora_motion.dart';

/// Snackbars and Undo for budget writes. Each Undo works from a captured
/// [ProviderContainer], so it still runs after the screen that started it
/// has closed.
abstract final class BudgetActions {
  /// True when a write may go ahead; offline it shows the snackbar instead.
  static bool requireOnline(BuildContext context, {required bool online}) {
    if (online) return true;
    SnackbarService.showWarning(context, BudgetCopy.needsConnection);
    return false;
  }

  /// "Added X" with Undo (soft-deletes the new line).
  static void addedUndo(
    BuildContext context, {
    required ProviderContainer container,
    required ProjectBudgetItem item,
  }) {
    final repo = container.read(projectBudgetRepositoryProvider);
    SnackbarService.showUndo(
      context,
      message: BudgetCopy.added(item.name),
      subtitle: BudgetFormat.money2(item.amount),
      onUndo: () => _run(context, container, item.projectId, () async {
        await repo.softDeleteItem(item.id);
      }),
    );
  }

  /// "Deleted X" with Undo (restores the line).
  static void deletedUndo(
    BuildContext context, {
    required ProviderContainer container,
    required ProjectBudgetItem item,
  }) {
    final repo = container.read(projectBudgetRepositoryProvider);
    SnackbarService.showUndo(
      context,
      message: BudgetCopy.deleted(item.name),
      subtitle: BudgetFormat.money2(item.amount),
      duration: AuroraMotion.undoDelete,
      onUndo: () => _run(context, container, item.projectId, () async {
        await repo.restoreItem(item.id);
      }),
    );
  }

  /// "Moved $620 from contingency" with Undo (moves it back).
  static void movedUndo(
    BuildContext context, {
    required ProviderContainer container,
    required String projectId,
    required String from,
    required String to,
    required double amount,
  }) {
    final repo = container.read(projectBudgetRepositoryProvider);
    SnackbarService.showUndo(
      context,
      message: BudgetCopy.movedFromContingency(BudgetFormat.money(amount)),
      onUndo: () => _run(context, container, projectId, () async {
        await repo.moveBudget(projectId, from: to, to: from, amount: amount);
      }),
    );
  }

  static Future<void> _run(
    BuildContext context,
    ProviderContainer container,
    String projectId,
    Future<void> Function() undo,
  ) async {
    try {
      await undo();
      container
        ..invalidate(projectBudgetProvider(projectId))
        ..invalidate(projectsProvider);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, BudgetCopy.undoFailed);
      }
    }
  }
}
