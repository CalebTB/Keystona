import 'package:supabase_flutter/supabase_flutter.dart';

import '../../subscription/models/free_limits.dart';
import '../models/project.dart';
import '../models/project_budget_item.dart';
import '../models/budget_category.dart';
import '../models/project_overview.dart';
import '../models/project_phase.dart';
import '../services/project_budget_service.dart';
import '../services/project_limit.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import 'projects_columns.dart';
import 'projects_repository.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

/// Supabase implementation. RLS is the auth layer; every query still filters
/// by `property_id` / `project_id` first and `deleted_at IS NULL`.
class SupabaseProjectsRepository implements ProjectsRepository {
  SupabaseProjectsRepository(this._ctx, {required bool Function() isPremium})
      : _isPremium = isPremium;

  static const _coverBucket = 'project-photos';
  static const _signedUrlSeconds = 3600;

  final ProjectsContext _ctx;
  final bool Function() _isPremium;

  SupabaseClient get _client => _ctx.client;

  /// Phase columns for the nested select (same list as the phase table).
  static const _nestedPhases = 'project_phases(${ProjectsColumns.phase})';

  Project _hydrate(Map<String, dynamic> row) {
    final project = Project.fromJson(row);
    final phases = _phasesOf(row);
    final counted = ProjectStatusService.counted(phases);
    final current = ProjectStatusService.currentPhase(phases);
    if (counted.isEmpty) return project;
    return project.copyWith(
      phaseCount: counted.length,
      currentPhaseIndex:
          current == null ? null : counted.indexWhere((p) => p.id == current.id),
      currentPhaseName: current?.name,
    );
  }

  List<ProjectPhase> _phasesOf(Map<String, dynamic> row) {
    final raw = row['project_phases'] as List<dynamic>?;
    if (raw == null) return const [];
    return ProjectStatusService.live([
      for (final p in raw.cast<Map<String, dynamic>>()) ProjectPhase.fromJson(p),
    ]);
  }

  @override
  Future<List<Project>> listProjects() async {
    final propertyId = await _ctx.propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = await _client
        .from('projects')
        .select('${ProjectsColumns.project}, $_nestedPhases')
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null)
        .order('updated_at', ascending: false);
    return ProjectsContext.rows(rows).map(_hydrate).toList();
  }

  @override
  Future<List<ProjectOverview>> listOverviews() async {
    final propertyId = await _ctx.propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = ProjectsContext.rows(await _client
        .from('projects')
        .select('${ProjectsColumns.project}, $_nestedPhases, '
            'project_contractors(emergency_contacts(name, company_name))')
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null)
        .order('updated_at', ascending: false));
    if (rows.isEmpty) return [];
    final ids = [for (final r in rows) r['id'] as String];

    final results = await Future.wait([
      _client
          .from('project_budget_categories')
          .select(ProjectsColumns.budgetCategory)
          .inFilter('project_id', ids),
      _client
          .from('project_budget_items')
          .select('id, project_id, user_id, name, category, estimated_cost, '
              'actual_cost, is_paid, is_return, purchased_on, created_at, '
              'updated_at')
          .inFilter('project_id', ids)
          .isFilter('deleted_at', null),
    ]);
    final categoriesBy = <String, List<BudgetCategory>>{};
    for (final r in ProjectsContext.rows(results[0])) {
      final c = BudgetCategory.fromJson(r);
      categoriesBy.putIfAbsent(c.projectId, () => []).add(c);
    }
    final itemsBy = <String, List<ProjectBudgetItem>>{};
    for (final r in ProjectsContext.rows(results[1])) {
      final i = ProjectBudgetItem.fromJson(r);
      itemsBy.putIfAbsent(i.projectId, () => []).add(i);
    }

    final coverPaths = {
      for (final r in rows)
        if (r['cover_photo_path'] != null) r['cover_photo_path'] as String,
    }.toList();
    final coverUrls = await _sign(coverPaths);

    return [
      for (final r in rows)
        _overview(r, categoriesBy[r['id']] ?? const [],
            itemsBy[r['id']] ?? const [], coverUrls),
    ];
  }

  ProjectOverview _overview(
    Map<String, dynamic> row,
    List<BudgetCategory> categories,
    List<ProjectBudgetItem> items,
    Map<String, String> coverUrls,
  ) {
    final project = _hydrate(row);
    final names = <String>[
      for (final pc in (row['project_contractors'] as List<dynamic>? ?? []))
        ...() {
          final c = (pc as Map<String, dynamic>)['emergency_contacts']
              as Map<String, dynamic>?;
          return [
            if (c?['name'] != null) c!['name'] as String,
            if (c?['company_name'] != null) c!['company_name'] as String,
          ];
        }(),
    ];
    final hasMoney =
        categories.isNotEmpty || items.isNotEmpty || project.estimatedBudget != null;
    return ProjectOverview(
      project: project,
      phases: _phasesOf(row),
      budget: hasMoney
          ? ProjectBudgetService.summarize(
              total: project.estimatedBudget,
              categories: categories,
              items: items,
            )
          : null,
      contractorNames: names,
      coverUrl: project.coverPhotoPath == null
          ? null
          : coverUrls[project.coverPhotoPath],
    );
  }

  Future<Map<String, String>> _sign(List<String> paths) async {
    if (paths.isEmpty) return {};
    try {
      final signed = await _client.storage
          .from(_coverBucket)
          .createSignedUrls(paths, _signedUrlSeconds);
      return {
        for (final s in signed)
          if (s.signedUrl.isNotEmpty) s.path: s.signedUrl,
      };
    } catch (_) {
      // note: a missing cover only shows the placeholder tile.
      return {};
    }
  }

  @override
  Future<Project?> getProject(String projectId) async {
    final row = await _client
        .from('projects')
        .select('${ProjectsColumns.project}, $_nestedPhases')
        .eq('id', projectId)
        .isFilter('deleted_at', null)
        .maybeSingle();
    return row == null ? null : _hydrate(row);
  }

  @override
  Future<int> countProjects() async {
    final propertyId = await _ctx.propertyIdOrNull();
    if (propertyId == null) return 0;
    final rows = await _client
        .from('projects')
        .select('id')
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null);
    return (rows as List).length;
  }

  @override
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
  }) async {
    final userId = _ctx.userId();
    final propertyId = await _ctx.propertyIdOrThrow();
    if (ProjectLimit.isReached(
      count: await countProjects(),
      isPremium: _isPremium(),
    )) {
      throw const ProjectLimitReachedException(ProjectLimit.free);
    }

    final row = await FreeLimits.mapServerLimit(() => _client
        .from('projects')
        .insert(normalizeWrite({
          'property_id': propertyId,
          'user_id': userId,
          'name': name,
          'project_type': projectType,
          'project_kind': projectKind,
          'work_type': workType,
          'status': status,
          'description': description,
          'planned_start_date': plannedStartDate,
          'planned_end_date': plannedEndDate,
          'estimated_budget': estimatedBudget,
          'system_id': systemId,
          'appliance_id': applianceId,
        }))
        .select(ProjectsColumns.project)
        .single());
    final project = Project.fromJson(row);

    try {
      if (phases.isNotEmpty) {
        await _client.from('project_phases').insert([
          for (var i = 0; i < phases.length; i++)
            normalizeWrite({
              'project_id': project.id,
              'user_id': userId,
              'name': phases[i].name,
              'description': phases[i].description,
              'sort_order': i + 1,
              'planned_start_date': phases[i].plannedStartDate,
              'planned_end_date': phases[i].plannedEndDate,
              'planned_budget': phases[i].plannedBudget,
            }),
        ]);
      }
      if (estimatedBudget != null && estimatedBudget > 0 && cushionPercent > 0) {
        await _client.from('project_budget_categories').insert({
          'project_id': project.id,
          'user_id': userId,
          'category': 'contingency',
          'planned_amount':
              ProjectPlanService.cushionAmount(estimatedBudget, cushionPercent),
        });
      }
    } catch (_) {
      try {
        await _client.from('projects').delete().eq('id', project.id);
      } catch (_) {
        // note: an empty project is harmless; the user can delete it.
      }
      rethrow;
    }
    return (await getProject(project.id)) ?? project;
  }

  static const _protected = {'id', 'user_id', 'property_id'};

  @override
  Future<Project> updateProject(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    final clean = normalizeWrite({
      for (final e in data.entries)
        if (!_protected.contains(e.key)) e.key: e.value,
    });
    final row = await _client
        .from('projects')
        .update(clean)
        .eq('id', projectId)
        .select(ProjectsColumns.project)
        .single();
    return Project.fromJson(row);
  }

  @override
  Future<Project> setStatus(
    String projectId,
    String status, {
    DateTime? actualStartDate,
    DateTime? actualEndDate,
    bool clearActualEndDate = false,
  }) =>
      updateProject(projectId, {
        'status': status,
        'actual_start_date': ?actualStartDate,
        if (clearActualEndDate)
          'actual_end_date': null
        else
          'actual_end_date': ?actualEndDate,
      });

  @override
  Future<Project> finishProject(String projectId, {DateTime? on}) =>
      setStatus(projectId, 'completed',
          actualEndDate: on ?? ProjectPlanService.dateOnly(DateTime.now()));

  @override
  Future<Project> reopenProject(String projectId,
          {String status = 'in_progress'}) =>
      setStatus(projectId, status, clearActualEndDate: true);

  @override
  Future<void> softDelete(String projectId) async {
    await _client
        .from('projects')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', projectId);
  }

  @override
  Future<Project> restore(String projectId) async {
    final row = await _client
        .from('projects')
        .update({'deleted_at': null})
        .eq('id', projectId)
        .select(ProjectsColumns.project)
        .single();
    return Project.fromJson(row);
  }

  @override
  Future<void> setCoverPhoto(String projectId, String? storagePath) async {
    await _client
        .from('projects')
        .update({'cover_photo_path': storagePath}).eq('id', projectId);
  }

  @override
  Future<List<ContactProjectLink>> projectsForContact(String contactId) async {
    final rows = ProjectsContext.rows(await _client
        .from('project_contractors')
        .select('id, role, project_id, projects!inner(id, name, status, '
            'planned_start_date, planned_end_date, actual_start_date, '
            'actual_end_date, deleted_at)')
        .eq('contact_id', contactId)
        .isFilter('projects.deleted_at', null));
    DateTime? date(Object? v) => v == null ? null : DateTime.parse(v as String);
    final links = [
      for (final r in rows)
        () {
          final p = r['projects'] as Map<String, dynamic>;
          return ContactProjectLink(
            projectId: r['project_id'] as String,
            projectName: p['name'] as String,
            status: p['status'] as String,
            projectContractorId: r['id'] as String,
            role: r['role'] as String?,
            startDate: date(p['actual_start_date']) ?? date(p['planned_start_date']),
            endDate: date(p['actual_end_date']) ?? date(p['planned_end_date']),
          );
        }(),
    ];
    links.sort((a, b) {
      final x = a.endDate ?? a.startDate;
      final y = b.endDate ?? b.startDate;
      if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
      return y.compareTo(x);
    });
    return links;
  }
}
