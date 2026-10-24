import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project.dart';
import '../models/project_phase.dart';
import '../services/project_status_service.dart';
import 'project_phases_repository_provider.dart';
import 'projects_repository_provider.dart';

part 'projdoc_lookup_provider.g.dart';

/// The project the contractor, document and note screens belong to (its name
/// is the eyebrow and the back label). Null when it is gone.
@riverpod
Future<Project?> projdocProject(Ref ref, String projectId) =>
    ref.watch(projectsRepositoryProvider).getProject(projectId);

/// The project's live phases in order (phase chips, the contractor's phase).
@riverpod
Future<List<ProjectPhase>> projdocPhases(Ref ref, String projectId) async {
  final phases =
      await ref.watch(projectPhasesRepositoryProvider).listPhases(projectId);
  return ProjectStatusService.live(phases);
}
