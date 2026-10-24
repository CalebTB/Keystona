import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_overview.dart';
import 'projects_repository_provider.dart';

part 'projects_provider.g.dart';

/// Every live project of the property with what a list card needs (phases,
/// budget summary, contractor names, cover). Read-only: all writes go through
/// `ProjectActions`, which invalidates this provider afterwards.
///
/// Other tracks call `ref.invalidate(projectsProvider)` after their writes.
@riverpod
class ProjectsNotifier extends _$ProjectsNotifier {
  @override
  Future<List<ProjectOverview>> build() =>
      ref.read(projectsRepositoryProvider).listOverviews();

  /// Pull-to-refresh and retry. The old list stays on screen while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
