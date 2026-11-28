import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_step.dart';
import '../repositories/project_steps_repository.dart';
import 'project_detail_data_provider.dart';
import 'project_next_steps_provider.dart';
import 'project_steps_repository_provider.dart';

part 'project_step_actions_provider.g.dart';

/// Writes on next steps: snooze (stored steps in the database, derived ones
/// for this session) and done. Methods throw; the screen shows a snackbar.
class ProjectStepActions {
  ProjectStepActions(this._repo, this._snoozed, this._refresh);

  final ProjectStepsRepository _repo;
  final SnoozedStepKeys _snoozed;
  final void Function(String projectId) _refresh;

  /// Hides [step] for [kSnoozeDays] days.
  Future<void> snooze(NextStep step) async {
    final id = step.stepId;
    if (id == null) {
      _snoozed.add(step.key);
    } else {
      await _repo.snooze(id, snoozeUntil());
    }
    _refresh(step.projectId);
  }

  /// Undo of [snooze].
  Future<void> unsnooze(NextStep step) async {
    final id = step.stepId;
    if (id == null) {
      _snoozed.remove(step.key);
    } else {
      await _repo.updateStep(id, {'snoozed_until': null});
    }
    _refresh(step.projectId);
  }

  /// Marks a stored step done or open again.
  Future<void> setDone(NextStep step, bool done) async {
    final id = step.stepId;
    if (id == null) return;
    await _repo.setDone(id, done);
    _refresh(step.projectId);
  }
}

@riverpod
ProjectStepActions projectStepActions(Ref ref) {
  // The container outlives this autoDispose provider; `ref.invalidate` on a
  // disposed ref throws (Riverpod 3.4) when a screen only `ref.read`s it.
  final container = ref.container;
  return ProjectStepActions(
    ref.watch(projectStepsRepositoryProvider),
    ref.read(snoozedStepKeysProvider.notifier),
    (projectId) {
      container.invalidate(projectNextStepsProvider);
      container.invalidate(projectDetailDataProvider(projectId));
    },
  );
}
