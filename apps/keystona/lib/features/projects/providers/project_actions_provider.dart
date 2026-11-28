import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project.dart';
import '../models/project_phase.dart';
import '../repositories/projects_repository.dart';
import '../services/project_plan_service.dart';
import 'project_detail_data_provider.dart';
import 'project_detail_provider.dart';
import 'project_next_steps_provider.dart';
import 'projects_provider.dart';
import 'projects_repository_provider.dart';

part 'project_actions_provider.g.dart';

/// Writes the Projects shell screens make: create, edit, start, hold, finish,
/// reopen, delete and restore. Each awaits the repository, then refreshes the
/// lists that show the project (the old data stays on screen while they
/// reload, so there is no loading flash).
///
/// Methods throw; the screen catches and shows a snackbar.
class ProjectActions {
  ProjectActions(this._repo, this._refresh);

  final ProjectsRepository _repo;
  final void Function(String? projectId) _refresh;

  Future<Project> create({
    required String name,
    required String projectType,
    String? projectKind,
    String workType = 'mixed',
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? estimatedBudget,
    int cushionPercent = 0,
    String? systemId,
    String? applianceId,
    List<NewPhaseDraft> phases = const [],
  }) async {
    final project = await _repo.createProject(
      name: name,
      projectType: projectType,
      projectKind: projectKind,
      workType: workType,
      plannedStartDate: plannedStartDate,
      plannedEndDate: plannedEndDate,
      estimatedBudget: estimatedBudget,
      cushionPercent: cushionPercent,
      systemId: systemId,
      applianceId: applianceId,
      phases: phases,
    );
    _refresh(project.id);
    return project;
  }

  Future<Project> update(String projectId, Map<String, dynamic> data) async {
    final project = await _repo.updateProject(projectId, data);
    _refresh(projectId);
    return project;
  }

  /// Planning -> in progress, with today as the actual start.
  Future<Project> start(String projectId) async {
    final project = await _repo.setStatus(
      projectId,
      'in_progress',
      actualStartDate: ProjectPlanService.dateOnly(DateTime.now()),
    );
    _refresh(projectId);
    return project;
  }

  Future<Project> hold(String projectId) => _setStatus(projectId, 'on_hold');

  Future<Project> resume(String projectId) =>
      _setStatus(projectId, 'in_progress');

  Future<Project> _setStatus(String projectId, String status) async {
    final project = await _repo.setStatus(projectId, status);
    _refresh(projectId);
    return project;
  }

  Future<Project> finish(String projectId) async {
    final project = await _repo.finishProject(projectId);
    _refresh(projectId);
    return project;
  }

  /// Undo of [finish]: back to [status] with the end date cleared.
  Future<Project> reopen(
    String projectId, {
    String status = 'in_progress',
  }) async {
    final project = await _repo.reopenProject(projectId, status: status);
    _refresh(projectId);
    return project;
  }

  /// Sets the cover photo (a storage path of one of the project's photos).
  Future<void> setCover(String projectId, String? storagePath) async {
    await _repo.setCoverPhoto(projectId, storagePath);
    _refresh(projectId);
  }

  Future<void> delete(String projectId) async {
    await _repo.softDelete(projectId);
    _refresh(projectId);
  }

  Future<Project> restore(String projectId) async {
    final project = await _repo.restore(projectId);
    _refresh(projectId);
    return project;
  }
}

@riverpod
ProjectActions projectActions(Ref ref) {
  final repo = ref.watch(projectsRepositoryProvider);
  // The container outlives this autoDispose provider: a screen that only
  // `ref.read`s the actions may see it disposed before the write returns, and
  // `ref.invalidate` on a disposed ref throws (Riverpod 3.4).
  final container = ref.container;
  return ProjectActions(repo, (projectId) {
    container.invalidate(projectsProvider);
    container.invalidate(projectNextStepsProvider);
    if (projectId != null) {
      container.invalidate(projectDetailProvider(projectId));
      container.invalidate(projectDetailDataProvider(projectId));
      container.invalidate(projectDoneDataProvider(projectId));
    }
  });
}
