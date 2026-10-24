import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/aurora_motion.dart';
import '../../core/widgets/snackbar_service.dart';
import 'models/project_phase.dart';
import 'phases_copy.dart';
import 'phases_online_guard.dart';
import 'providers/project_phases_provider.dart';
import 'providers/project_phases_repository_provider.dart';

/// Delete a phase and offer Undo (shared by PhasesEditor and PhaseEdit).
///
/// The Undo works on the provider container, not on the screen, so it still
/// restores the phase after the screen that deleted it was closed.
abstract final class PhasesDeleteFlow {
  /// Soft deletes [phase]. Returns true when it was deleted. Offline or on a
  /// failure it says so and returns false.
  static Future<bool> delete(
    BuildContext context,
    WidgetRef ref,
    ProjectPhase phase,
  ) async {
    if (!PhasesOnlineGuard.ensure(context, ref)) return false;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectPhasesProvider(phase.projectId).notifier);
    try {
      await notifier.softDelete(phase.id);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhasesCopy.couldNotDelete);
      }
      return false;
    }
    if (!context.mounted) return true;
    SnackbarService.showUndo(
      context,
      message: PhasesCopy.deleted(phase.name),
      subtitle: PhasesCopy.deletedSub,
      duration: AuroraDurations.undoDelete,
      onUndo: () => _restore(container, context, phase),
    );
    return true;
  }

  static Future<void> _restore(
    ProviderContainer container,
    BuildContext context,
    ProjectPhase phase,
  ) async {
    try {
      await container
          .read(projectPhasesRepositoryProvider)
          .restorePhase(phase.id);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhasesCopy.couldNotRestore);
      }
    }
    container.invalidate(projectPhasesProvider(phase.projectId));
  }
}
