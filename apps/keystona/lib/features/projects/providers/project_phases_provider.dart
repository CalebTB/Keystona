import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_phase.dart';
import '../repositories/project_phases_repository.dart';
import '../services/project_status_service.dart';
import 'project_detail_provider.dart';
import 'project_phases_repository_provider.dart';

part 'project_phases_provider.g.dart';

/// The live phases of one project, in `sort_order`.
///
/// Every write is optimistic (the list never flips to a skeleton): the local
/// list changes first, the repository is called after, and a failure puts the
/// previous list back and rethrows so the screen can say so. Reads and writes
/// go through [projectPhasesRepositoryProvider]; nothing here knows Supabase.
@riverpod
class ProjectPhasesNotifier extends _$ProjectPhasesNotifier {
  @override
  Future<List<ProjectPhase>> build(String projectId) =>
      ref.watch(projectPhasesRepositoryProvider).listPhases(projectId);

  ProjectPhasesRepository get _repo =>
      ref.read(projectPhasesRepositoryProvider);

  /// Pull-to-refresh: refetches without flashing the skeleton.
  Future<void> refresh() async {
    final repo = _repo;
    final next = await AsyncValue.guard(() => repo.listPhases(projectId));
    if (ref.mounted) state = next;
  }

  /// Appends a phase named [name]; by default Planned without dates.
  Future<ProjectPhase> add(
    String name, {
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? plannedBudget,
  }) async {
    final text = description?.trim();
    final phase = await _repo.addPhase(
      projectId,
      name: name.trim(),
      description: text == null || text.isEmpty ? null : text,
      plannedStartDate: plannedStartDate,
      plannedEndDate: plannedEndDate,
      plannedBudget: plannedBudget,
    );
    if (!ref.mounted) return phase;
    _set([...?state.value, phase]);
    _syncProject();
    return phase;
  }

  /// Saves the fields of PhaseEdit. A null date or budget clears it.
  Future<void> saveDetails(
    String id, {
    required String name,
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? plannedBudget,
  }) {
    final trimmed = description?.trim();
    final text = trimmed == null || trimmed.isEmpty ? null : trimmed;
    return _write(
      id,
      (p) => p.copyWith(
        name: name.trim(),
        description: text,
        plannedStartDate: plannedStartDate,
        plannedEndDate: plannedEndDate,
        plannedBudget: plannedBudget,
      ),
      (repo) => repo.updatePhase(id, {
        'name': name.trim(),
        'description': text,
        'planned_start_date': plannedStartDate,
        'planned_end_date': plannedEndDate,
        'planned_budget': plannedBudget,
      }),
    );
  }

  /// Planned / Active / Done / Skip (`planning`, `in_progress`, `completed`,
  /// `cancelled`); the repository keeps the actual dates in step.
  Future<void> setStatus(String id, String status) => _write(
    id,
    (p) => p.copyWith(status: status),
    (repo) => repo.setPhaseStatus(id, status),
  );

  /// Rewrites the order to [orderedIds]; dates stay with their phase.
  Future<void> reorder(List<String> orderedIds) async {
    final previous = state.value;
    if (previous == null) return;
    final byId = {for (final p in previous) p.id: p};
    _set([
      for (var i = 0; i < orderedIds.length; i++)
        if (byId[orderedIds[i]] != null)
          byId[orderedIds[i]]!.copyWith(sortOrder: i + 1),
    ]);
    try {
      await _repo.reorder(projectId, orderedIds);
    } catch (_) {
      if (ref.mounted) _set(previous);
      rethrow;
    }
  }

  /// Soft delete; budget items and notes keep their project link.
  Future<void> softDelete(String id) async {
    final previous = state.value;
    if (previous == null) return;
    _set([
      for (final p in previous)
        if (p.id != id) p,
    ]);
    final container = ref.container;
    try {
      await _repo.softDeletePhase(id);
    } catch (_) {
      if (ref.mounted) _set(previous);
      rethrow;
    }
    // The container outlives this notifier, so the project row still refreshes.
    container.invalidate(projectDetailProvider(projectId));
  }

  /// Undo of [softDelete].
  Future<void> restore(String id) async {
    final phase = await _repo.restorePhase(id);
    if (!ref.mounted) return;
    _set([...?state.value, phase]);
    _syncProject();
  }

  Future<void> _write(
    String id,
    ProjectPhase Function(ProjectPhase) optimistic,
    Future<ProjectPhase> Function(ProjectPhasesRepository) write,
  ) async {
    final previous = state.value;
    if (previous != null) {
      _set([for (final p in previous) p.id == id ? optimistic(p) : p]);
    }
    try {
      final saved = await write(_repo);
      if (!ref.mounted) return;
      _set([
        for (final p in state.value ?? const <ProjectPhase>[])
          p.id == id ? saved : p,
      ]);
    } catch (_) {
      if (ref.mounted && previous != null) _set(previous);
      rethrow;
    }
  }

  void _set(List<ProjectPhase> phases) =>
      state = AsyncData(ProjectStatusService.live(phases));

  /// The project row carries `phase_count`; refetch it after a change.
  void _syncProject() => ref.invalidate(projectDetailProvider(projectId));
}
