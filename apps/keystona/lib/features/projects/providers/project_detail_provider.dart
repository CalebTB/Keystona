import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project.dart';
import 'projects_repository_provider.dart';

part 'project_detail_provider.g.dart';

/// Thrown when a project id has no live row (deleted, or not the user's).
class ProjectNotFoundException implements Exception {
  const ProjectNotFoundException(this.projectId);
  final String projectId;

  @override
  String toString() => 'ProjectNotFoundException($projectId)';
}

/// Loads and caches a single project by [projectId] through the repository.
///
/// Auto-disposed on pop. Other project screens invalidate it after a write
/// (`ref.invalidate(projectDetailProvider(id))`); the detail data provider
/// watches it, so one invalidate refreshes both.
@riverpod
class ProjectDetailNotifier extends _$ProjectDetailNotifier {
  @override
  Future<Project> build(String projectId) => _fetch();

  /// Refetches the project (keeps the old one on screen while loading).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<Project> _fetch() async {
    final project =
        await ref.read(projectsRepositoryProvider).getProject(projectId);
    if (project == null) throw ProjectNotFoundException(projectId);
    return project;
  }
}
