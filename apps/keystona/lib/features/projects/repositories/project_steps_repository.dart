import '../models/project_step.dart';

/// Data access for user-made next steps (`project_steps`). Steps derived from
/// project data are never stored; see `ProjectStatusService.deriveSteps`.
/// Steps are hard deleted; Undo = [restoreStep].
abstract interface class ProjectStepsRepository {
  /// Steps of one project, open ones first (due date, then created); done
  /// steps only with [includeDone].
  Future<List<ProjectStep>> listSteps(String projectId, {bool includeDone = false});

  /// Open steps across the user's projects that are not snoozed past
  /// [today] (default now) - for the cross-project Next step card.
  Future<List<ProjectStep>> openStepsForProperty({DateTime? today});

  Future<ProjectStep> addStep(
    String projectId, {
    required String title,
    String kind = 'todo',
    String? phaseId,
    DateTime? dueDate,
    String? contactId,
  });

  /// Updates the given columns (never `id`, `user_id`, `project_id`).
  Future<ProjectStep> updateStep(String stepId, Map<String, dynamic> data);

  /// Marks done (`done_at` = now) or reopens.
  Future<ProjectStep> setDone(String stepId, bool done);

  /// Hides the step until [until] (`snoozed_until`).
  Future<ProjectStep> snooze(String stepId, DateTime until);

  Future<void> deleteStep(String stepId);

  /// Undo of [deleteStep] (re-insert with the old id).
  Future<ProjectStep> restoreStep(ProjectStep step);
}
