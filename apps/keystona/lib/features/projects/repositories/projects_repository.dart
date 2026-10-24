import '../models/project.dart';
import '../models/project_overview.dart';
import '../models/project_phase.dart';

/// Thrown by [ProjectsRepository.createProject] when a free-plan user already
/// has [limit] projects (every non-deleted project counts, whatever its
/// status). The UI shows the upgrade sheet.
class ProjectLimitReachedException implements Exception {
  const ProjectLimitReachedException(this.limit);
  final int limit;

  @override
  String toString() => 'ProjectLimitReachedException(limit: $limit)';
}

/// Data access for projects. Screens and providers depend on this interface
/// only; tests override it with `FakeProjectsRepository`.
///
/// All methods throw on failure (the UI catches and shows a snackbar). Maps
/// use snake_case column names; a `DateTime` value is written as a date for
/// DATE columns. `user_id` and `property_id` are added by the
/// implementation. Soft delete and restore are plain `deleted_at` updates
/// (no RPCs); a deleted project hides all its children.
abstract interface class ProjectsRepository {
  /// Non-deleted projects of the user's property, most recently updated
  /// first, with [Project.phaseCount], [Project.currentPhaseIndex] and
  /// [Project.currentPhaseName] filled from the live phases. Empty without a
  /// property.
  Future<List<Project>> listProjects();

  /// The same projects with phases, budget summary, contractor names and a
  /// signed cover URL, loaded in a handful of queries (list cards, search,
  /// header counts).
  Future<List<ProjectOverview>> listOverviews();

  /// One project, or null when missing or deleted.
  Future<Project?> getProject(String projectId);

  /// How many non-deleted projects the property has (free limit input).
  Future<int> countProjects();

  /// Creates a project with its phases and, when [cushionPercent] > 0 and a
  /// budget is given, a Contingency category for the cushion. Free plan:
  /// throws [ProjectLimitReachedException] when 2 projects already exist.
  /// If a child insert fails the project is removed again and the error is
  /// rethrown.
  Future<Project> createProject({
    required String name,
    required String projectType,
    String? projectKind,
    String workType = 'mixed',
    String status = 'planning',
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? estimatedBudget,
    int cushionPercent = 0,
    String? systemId,
    String? applianceId,
    List<NewPhaseDraft> phases = const [],
  });

  /// Updates the given columns (never `id`, `user_id`, `property_id`).
  Future<Project> updateProject(String projectId, Map<String, dynamic> data);

  /// Sets the status and, when given, the actual dates.
  Future<Project> setStatus(
    String projectId,
    String status, {
    DateTime? actualStartDate,
    DateTime? actualEndDate,
    bool clearActualEndDate = false,
  });

  /// Mark finished: status completed, `actual_end_date` = [on] (default
  /// today). Undo with [reopenProject].
  Future<Project> finishProject(String projectId, {DateTime? on});

  /// Undo of finish: back to [status], `actual_end_date` cleared.
  Future<Project> reopenProject(String projectId, {String status = 'in_progress'});

  /// Soft delete: the project and everything linked to it vanish and its
  /// free-plan slot is freed.
  Future<void> softDelete(String projectId);

  /// Undo of [softDelete].
  Future<Project> restore(String projectId);

  /// Sets or clears (`null`) the cover photo path of the project.
  Future<void> setCoverPhoto(String projectId, String? storagePath);

  /// Projects this contact (from the Emergency contact pool) worked on, most
  /// recent first. For Sprint 4's contact detail "Work at your home".
  Future<List<ContactProjectLink>> projectsForContact(String contactId);
}
