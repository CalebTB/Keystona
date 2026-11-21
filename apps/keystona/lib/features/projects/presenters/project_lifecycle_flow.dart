import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../models/project.dart';
import '../models/project_phase.dart';
import '../projects_copy.dart';
import '../providers/project_actions_provider.dart';
import '../services/project_status_service.dart';
import '../widgets/project_finish_sheet.dart';
import 'project_routes.dart';
import '../../../core/theme/aurora_motion.dart';

/// What the project menu does: edit, start, hold, resume, finish, reopen and
/// delete, each with its offline check, snackbar and Undo. Reads what it
/// needs from [ref] before any await.
class ProjectLifecycleFlow {
  ProjectLifecycleFlow({
    required this.context,
    required this.ref,
    required this.project,
    this.phases = const [],
    this.onGone,
  });

  final BuildContext context;
  final WidgetRef ref;
  final Project project;
  final List<ProjectPhase> phases;

  /// Called after a delete, to leave the screen.
  final VoidCallback? onGone;

  bool get _online => ref.read(isOnlineProvider).value ?? true;

  bool _requireOnline() {
    if (_online) return true;
    SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
    return false;
  }

  /// The "Edit" sheet: edit details plus the moves that fit the status.
  Future<void> openMenu() async {
    final items = _menuItems();
    final index = await AuroraSheet.actionSheet(
      context,
      title: ProjectsCopy.menuTitle,
      actions: [
        for (final i in items)
          AuroraSheetAction(label: i.label, destructive: i.destructive),
      ],
    );
    if (index == null || !context.mounted) return;
    await items[index].run();
  }

  List<({String label, bool destructive, Future<void> Function() run})>
  _menuItems() {
    final status = project.status;
    return [
      (label: ProjectsCopy.menuEdit, destructive: false, run: edit),
      if (status == 'planning')
        (label: ProjectsCopy.menuStart, destructive: false, run: start),
      if (status == 'in_progress')
        (label: ProjectsCopy.menuHold, destructive: false, run: hold),
      if (status == 'on_hold')
        (label: ProjectsCopy.menuResume, destructive: false, run: resume),
      if (status == 'in_progress' || status == 'on_hold')
        (label: ProjectsCopy.menuFinish, destructive: false, run: finish),
      if (status == 'completed')
        (label: ProjectsCopy.menuReopen, destructive: false, run: reopen),
      (label: ProjectsCopy.menuDelete, destructive: true, run: delete),
    ];
  }

  Future<void> edit() async {
    await context.push(ProjectRoutes.edit(project.id), extra: project);
  }

  Future<void> start() =>
      _move((a) => a.start(project.id), ProjectsCopy.startedSnack);

  Future<void> hold() =>
      _move((a) => a.hold(project.id), ProjectsCopy.heldSnack);

  Future<void> resume() =>
      _move((a) => a.resume(project.id), ProjectsCopy.resumedSnack);

  Future<void> reopen() =>
      _move((a) => a.reopen(project.id), ProjectsCopy.reopenedSnack);

  Future<void> _move(
    Future<Object?> Function(ProjectActions actions) write,
    String message,
  ) async {
    if (!_requireOnline()) return;
    final actions = ref.read(projectActionsProvider);
    try {
      await write(actions);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ProjectsCopy.saveFailed);
      }
      return;
    }
    if (context.mounted) SnackbarService.showSuccess(context, message);
  }

  /// Asks, then marks the project finished; Undo reopens it.
  Future<void> finish() async {
    if (!_requireOnline()) return;
    final all = ProjectStatusService.canOfferFinish(project, phases);
    final ok = await ProjectFinishSheet.show(context, allPhasesDone: all);
    if (!ok || !context.mounted) return;
    final actions = ref.read(projectActionsProvider);
    final before = project.status;
    try {
      await actions.finish(project.id);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ProjectsCopy.finishFailed);
      }
      return;
    }
    if (!context.mounted) return;
    SnackbarService.showUndo(
      context,
      message: ProjectsCopy.finishedSnack,
      onUndo: () async {
        try {
          await actions.reopen(project.id, status: before);
        } catch (_) {
          // note: a failed undo leaves the project finished; reopen it from the menu.
        }
      },
    );
  }

  /// Confirms, then deletes the project and everything linked to it; Undo
  /// restores it.
  Future<void> delete() async {
    if (!_requireOnline()) return;
    final ok = await ConfirmDialog.show(
      context,
      title: ProjectsCopy.deleteTitle,
      message: ProjectsCopy.deleteBody,
      confirmLabel: ProjectsCopy.deleteConfirm,
      cancelLabel: ProjectsCopy.deleteCancel,
      onConfirm: () {},
    );
    if (ok != true || !context.mounted) return;
    final actions = ref.read(projectActionsProvider);
    try {
      await actions.delete(project.id);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ProjectsCopy.deleteFailed);
      }
      return;
    }
    if (!context.mounted) return;
    SnackbarService.showUndo(
      context,
      message: ProjectsCopy.deletedSnack,
      duration: AuroraMotion.undoDelete,
      onUndo: () async {
        try {
          await actions.restore(project.id);
        } catch (_) {
          // note: the project stays deleted; the person can try again from a new one.
        }
      },
    );
    onGone?.call();
  }
}
