import '../models/project_phase.dart';

/// Data access for the phases of a project. Soft delete / restore are plain
/// `deleted_at` updates. Phase statuses are the DB values (`planning`,
/// `in_progress`, `completed`, `cancelled`, `on_hold`); the kit words are
/// Planned / Active / Done / Skip.
abstract interface class ProjectPhasesRepository {
  /// Live phases (not deleted) sorted by `sort_order`, skipped ones included.
  Future<List<ProjectPhase>> listPhases(String projectId);

  /// Appends a phase (`sort_order` = last + 1).
  Future<ProjectPhase> addPhase(
    String projectId, {
    required String name,
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? plannedBudget,
    String status = 'planning',
  });

  /// Appends several phases in order (template start).
  Future<List<ProjectPhase>> addPhases(
    String projectId,
    List<NewPhaseDraft> drafts,
  );

  /// Updates the given columns (never `id`, `user_id`, `project_id`).
  Future<ProjectPhase> updatePhase(String phaseId, Map<String, dynamic> data);

  /// Sets the status and keeps the actual dates in step: `in_progress` sets
  /// `actual_start_date` (today) when empty; `completed` sets
  /// `actual_end_date` (today) and an empty start; `planning` clears both
  /// actual dates.
  Future<ProjectPhase> setPhaseStatus(String phaseId, String status);

  /// Rewrites `sort_order` (1-based) to follow [orderedPhaseIds]. Dates stay
  /// with their phase.
  Future<void> reorder(String projectId, List<String> orderedPhaseIds);

  /// Soft delete; budget items and notes keep their project link.
  Future<void> softDeletePhase(String phaseId);

  /// Undo of [softDeletePhase].
  Future<ProjectPhase> restorePhase(String phaseId);

  /// Template phases for a `project_type` from `project_phase_templates`.
  Future<List<PhaseTemplate>> loadPhaseTemplates(String projectType);
}
