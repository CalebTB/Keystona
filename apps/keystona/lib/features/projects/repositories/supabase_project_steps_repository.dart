import '../models/project_step.dart';
import '../services/project_plan_service.dart';
import 'project_steps_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectStepsRepository implements ProjectStepsRepository {
  SupabaseProjectStepsRepository(this._ctx);

  final ProjectsContext _ctx;

  @override
  Future<List<ProjectStep>> listSteps(
    String projectId, {
    bool includeDone = false,
  }) async {
    var query = _ctx.client
        .from('project_steps')
        .select(ProjectsColumns.step)
        .eq('project_id', projectId);
    if (!includeDone) query = query.isFilter('done_at', null);
    final rows = await query
        .order('due_date', ascending: true, nullsFirst: false)
        .order('created_at', ascending: true);
    return ProjectsContext.rows(rows).map(ProjectStep.fromJson).toList();
  }

  @override
  Future<List<ProjectStep>> openStepsForProperty({DateTime? today}) async {
    final propertyId = await _ctx.propertyIdOrNull();
    if (propertyId == null) return [];
    final projects = await _ctx.client
        .from('projects')
        .select('id')
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null);
    final ids = [for (final p in ProjectsContext.rows(projects)) p['id'] as String];
    if (ids.isEmpty) return [];
    final day = dateOnlyString(today ?? DateTime.now());
    final rows = await _ctx.client
        .from('project_steps')
        .select(ProjectsColumns.step)
        .inFilter('project_id', ids)
        .isFilter('done_at', null)
        .or('snoozed_until.is.null,snoozed_until.lte.$day')
        .order('due_date', ascending: true, nullsFirst: false)
        .order('created_at', ascending: true);
    return ProjectsContext.rows(rows).map(ProjectStep.fromJson).toList();
  }

  @override
  Future<ProjectStep> addStep(
    String projectId, {
    required String title,
    String kind = 'todo',
    String? phaseId,
    DateTime? dueDate,
    String? contactId,
  }) async {
    final row = await _ctx.client
        .from('project_steps')
        .insert(normalizeWrite({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'title': title,
          'kind': kind,
          'phase_id': phaseId,
          'due_date': dueDate,
          'contact_id': contactId,
        }))
        .select(ProjectsColumns.step)
        .single();
    return ProjectStep.fromJson(row);
  }

  static const _protected = {'id', 'user_id', 'project_id'};

  @override
  Future<ProjectStep> updateStep(String stepId, Map<String, dynamic> data) async {
    final row = await _ctx.client
        .from('project_steps')
        .update(normalizeWrite({
          for (final e in data.entries)
            if (!_protected.contains(e.key)) e.key: e.value,
        }))
        .eq('id', stepId)
        .select(ProjectsColumns.step)
        .single();
    return ProjectStep.fromJson(row);
  }

  @override
  Future<ProjectStep> setDone(String stepId, bool done) =>
      updateStep(stepId, {'done_at': done ? DateTime.now() : null});

  @override
  Future<ProjectStep> snooze(String stepId, DateTime until) =>
      updateStep(stepId, {'snoozed_until': ProjectPlanService.dateOnly(until)});

  @override
  Future<void> deleteStep(String stepId) async {
    await _ctx.client.from('project_steps').delete().eq('id', stepId);
  }

  @override
  Future<ProjectStep> restoreStep(ProjectStep step) async {
    final row = await _ctx.client
        .from('project_steps')
        .insert(normalizeWrite({
          'id': step.id,
          'project_id': step.projectId,
          'user_id': _ctx.userId(),
          'title': step.title,
          'kind': step.kind,
          'phase_id': step.phaseId,
          'due_date': step.dueDate,
          'done_at': step.doneAt,
          'contact_id': step.contactId,
          'snoozed_until': step.snoozedUntil,
        }))
        .select(ProjectsColumns.step)
        .single();
    return ProjectStep.fromJson(row);
  }
}
