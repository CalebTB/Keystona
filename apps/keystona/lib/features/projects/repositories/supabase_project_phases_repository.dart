import '../models/project_phase.dart';
import '../services/project_plan_service.dart';
import 'project_phases_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectPhasesRepository implements ProjectPhasesRepository {
  SupabaseProjectPhasesRepository(this._ctx);

  final ProjectsContext _ctx;

  @override
  Future<List<ProjectPhase>> listPhases(String projectId) async {
    final rows = await _ctx.client
        .from('project_phases')
        .select(ProjectsColumns.phase)
        .eq('project_id', projectId)
        .isFilter('deleted_at', null)
        .order('sort_order', ascending: true);
    return ProjectsContext.rows(rows).map(ProjectPhase.fromJson).toList();
  }

  Future<int> _nextOrder(String projectId) async {
    final row = await _ctx.client
        .from('project_phases')
        .select('sort_order')
        .eq('project_id', projectId)
        .order('sort_order', ascending: false)
        .limit(1)
        .maybeSingle();
    return ((row?['sort_order'] as num?)?.toInt() ?? 0) + 1;
  }

  @override
  Future<ProjectPhase> addPhase(
    String projectId, {
    required String name,
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? plannedBudget,
    String status = 'planning',
  }) async {
    final row = await _ctx.client
        .from('project_phases')
        .insert(normalizeWrite({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'name': name,
          'description': description,
          'status': status,
          'sort_order': await _nextOrder(projectId),
          'planned_start_date': plannedStartDate,
          'planned_end_date': plannedEndDate,
          'planned_budget': plannedBudget,
        }))
        .select(ProjectsColumns.phase)
        .single();
    return ProjectPhase.fromJson(row);
  }

  @override
  Future<List<ProjectPhase>> addPhases(
    String projectId,
    List<NewPhaseDraft> drafts,
  ) async {
    if (drafts.isEmpty) return [];
    final userId = _ctx.userId();
    final start = await _nextOrder(projectId);
    final rows = await _ctx.client
        .from('project_phases')
        .insert([
          for (var i = 0; i < drafts.length; i++)
            normalizeWrite({
              'project_id': projectId,
              'user_id': userId,
              'name': drafts[i].name,
              'description': drafts[i].description,
              'sort_order': start + i,
              'planned_start_date': drafts[i].plannedStartDate,
              'planned_end_date': drafts[i].plannedEndDate,
              'planned_budget': drafts[i].plannedBudget,
            }),
        ])
        .select(ProjectsColumns.phase);
    return ProjectsContext.rows(rows).map(ProjectPhase.fromJson).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  static const _protected = {'id', 'user_id', 'project_id'};

  @override
  Future<ProjectPhase> updatePhase(
    String phaseId,
    Map<String, dynamic> data,
  ) async {
    final row = await _ctx.client
        .from('project_phases')
        .update(normalizeWrite({
          for (final e in data.entries)
            if (!_protected.contains(e.key)) e.key: e.value,
        }))
        .eq('id', phaseId)
        .select(ProjectsColumns.phase)
        .single();
    return ProjectPhase.fromJson(row);
  }

  @override
  Future<ProjectPhase> setPhaseStatus(String phaseId, String status) async {
    final current = await _ctx.client
        .from('project_phases')
        .select('actual_start_date, actual_end_date')
        .eq('id', phaseId)
        .single();
    final today = ProjectPlanService.dateOnly(DateTime.now());
    final data = <String, dynamic>{'status': status};
    switch (status) {
      case 'in_progress':
        if (current['actual_start_date'] == null) {
          data['actual_start_date'] = today;
        }
        data['actual_end_date'] = null;
      case 'completed':
        if (current['actual_start_date'] == null) {
          data['actual_start_date'] = today;
        }
        data['actual_end_date'] = today;
      case 'planning':
        data['actual_start_date'] = null;
        data['actual_end_date'] = null;
    }
    return updatePhase(phaseId, data);
  }

  @override
  Future<void> reorder(String projectId, List<String> orderedPhaseIds) async {
    for (var i = 0; i < orderedPhaseIds.length; i++) {
      await _ctx.client
          .from('project_phases')
          .update({'sort_order': i + 1})
          .eq('id', orderedPhaseIds[i])
          .eq('project_id', projectId);
    }
  }

  @override
  Future<void> softDeletePhase(String phaseId) async {
    await _ctx.client
        .from('project_phases')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', phaseId);
  }

  @override
  Future<ProjectPhase> restorePhase(String phaseId) async {
    final row = await _ctx.client
        .from('project_phases')
        .update({'deleted_at': null})
        .eq('id', phaseId)
        .select(ProjectsColumns.phase)
        .single();
    return ProjectPhase.fromJson(row);
  }

  @override
  Future<List<PhaseTemplate>> loadPhaseTemplates(String projectType) async {
    final rows = await _ctx.client
        .from('project_phase_templates')
        .select('id, project_type, name, description, sort_order')
        .eq('project_type', projectType)
        .order('sort_order', ascending: true);
    return ProjectsContext.rows(rows).map(PhaseTemplate.fromMap).toList();
  }
}
