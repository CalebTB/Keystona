// The toast context is the root navigator's, captured before any await: it
// outlives the row that started the action, and every use checks `mounted`.
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/snackbar_service.dart';
import '../../../maintenance/models/maintenance_task.dart';
import '../../../maintenance/providers/maintenance_tasks_provider.dart';
import '../../../maintenance/widgets/actions/task_menu.dart';
import '../../../maintenance/widgets/actions/task_skip_sheet.dart';
import '../../home_copy.dart';
import '../../home_nav.dart';
import '../../home_problem_copy.dart';
import '../../models/home_task.dart';
import '../../providers/home_provider.dart';

/// What the overdue card's buttons do. Plain Dart over a context and a ref so
/// the card itself stays presentational.
class OverdueActions {
  const OverdueActions(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;

  /// Checks [task] off (optimistic, queued offline) and shows an Undo toast.
  /// A failure puts the task back (the notifier rolls back) and says so.
  Future<void> markDone(HomeTask task) async {
    final toast = Navigator.of(_context, rootNavigator: true).context;
    final notifier = _ref.read(homeProvider.notifier);
    try {
      final outcome = await notifier.markDone(task.id);
      if (!toast.mounted) return;
      SnackbarService.showUndo(
        toast,
        message: HomeCopy.markedDone,
        subtitle: task.name,
        onUndo: () async {
          try {
            await notifier.undoMarkDone(outcome);
          } catch (_) {
            if (toast.mounted) {
              SnackbarService.showError(toast, HomeProblemCopy.undoFailed);
            }
          }
        },
      );
    } catch (_) {
      if (toast.mounted) {
        SnackbarService.showError(toast, HomeProblemCopy.markDoneFailed);
      }
    }
  }

  /// "Snooze" opens the existing skip sheet (D6). Falls back to the task's
  /// detail when the maintenance list does not have it.
  Future<void> snooze(HomeTask task) async {
    final found = await _maintenanceTask(task.id);
    if (!_context.mounted) return;
    if (found == null) return HomeNav.task(_context, task.id);
    await TaskSkipSheet.show(_context, _ref, found);
  }

  /// Long-press menu of a row.
  Future<void> menu(HomeTask task) async {
    final found = await _maintenanceTask(task.id);
    if (!_context.mounted) return;
    if (found == null) return HomeNav.task(_context, task.id);
    await TaskMenu.show(_context, _ref, found);
  }

  Future<MaintenanceTask?> _maintenanceTask(String id) async {
    final notifier = _ref.read(maintenanceTasksProvider.notifier);
    try {
      await _ref.read(maintenanceTasksProvider.future);
    } catch (_) {
      return null;
    }
    return notifier.taskById(id);
  }
}
