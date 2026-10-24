import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../../emergency/services/call_launcher.dart';
import '../projects_copy.dart';
import '../providers/project_next_steps_provider.dart';
import '../providers/project_step_actions_provider.dart';

/// What the Next step card's buttons do: call, open the project, snooze with
/// an Undo snackbar. Reads what it needs from [ref] before any await.
class ProjectNextStepFlow {
  ProjectNextStepFlow({
    required this.context,
    required this.ref,
    required this.entry,
  });

  final BuildContext context;
  final WidgetRef ref;
  final NextStepEntry entry;

  String get primaryLabel => entry.call == null
      ? ProjectsCopy.openProject
      : ProjectsCopy.callLabel(entry.call!.name);

  /// Dials the contractor, or opens the project when nobody can be called.
  Future<void> primary(ValueChanged<String> open) async {
    final call = entry.call;
    if (call == null) {
      open(entry.step.projectId);
      return;
    }
    final ok = await CallLauncher.dial(call.phone);
    if (!ok && context.mounted) {
      SnackbarService.showError(context, ProjectsCopy.dialFailed);
    }
  }

  /// Hides the step for a few days; Undo brings it back.
  Future<void> snooze() async {
    final step = entry.step;
    final stored = step.stepId != null;
    if (stored && !(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
      return;
    }
    final actions = ref.read(projectStepActionsProvider);
    try {
      await actions.snooze(step);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ProjectsCopy.snoozeFailed);
      }
      return;
    }
    if (!context.mounted) return;
    SnackbarService.showUndo(
      context,
      message: ProjectsCopy.snoozed(kSnoozeDays),
      onUndo: () async {
        try {
          await actions.unsnooze(step);
        } catch (_) {
          // note: a failed undo leaves the step snoozed; it comes back on its own.
        }
      },
    );
  }
}
