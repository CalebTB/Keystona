import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/home_snapshot.dart';
import '../models/home_task.dart';
import '../services/away_service.dart';
import '../services/home_banners_service.dart';
import '../services/home_format.dart';
import '../services/home_season.dart';
import '../services/home_state_service.dart';
import '../services/insights_service.dart';
import '../services/setup_steps_service.dart';
import 'home_columns.dart';
import 'home_repository.dart';
import 'home_row_mapper.dart';

/// Supabase implementation. RLS is the auth layer; every query still filters
/// by `property_id` first and `deleted_at IS NULL`, and runs in parallel.
class SupabaseHomeRepository implements HomeRepository {
  SupabaseHomeRepository(this._client, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SupabaseClient _client;
  final DateTime Function() _clock;

  /// Tasks due within this many days are "Coming up".
  static const int _comingUpDays = 30;

  /// Rows the panel shows.
  static const int _upcomingRows = 3;
  static const int _doneRows = 4;

  /// How far back completions are read (covers the 30-day Done tab and the
  /// 30-day "paused" rule).
  static const int _completionDays = 100;
  static const int _doneDays = 30;
  static const int _weekDays = 7;

  static const List<String> _liveSystemStatuses = ['active', 'needs_repair'];

  String _userId() {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    return user.id;
  }

  static List<Map<String, dynamic>> _rows(Object? data) =>
      (data as List<dynamic>).cast<Map<String, dynamic>>();

  @override
  Future<HomeSnapshot> loadSnapshot() async {
    final userId = _userId();
    final now = _clock();
    final today = HomeFormat.dateOnly(now);
    final profile = await _client
        .from('profiles')
        .select(HomeColumns.profile)
        .eq('id', userId)
        .maybeSingle();
    final user = _client.auth.currentUser;
    final fallback = (user?.userMetadata?['full_name'] as String?)
        ?.trim()
        .split(' ')
        .first;
    final firstName = HomeRowMapper.firstName(
      profile?['display_name'] as String?,
      fallback == null || fallback.isEmpty ? 'there' : fallback,
    );
    final lastOpen = HomeRowMapper.date(profile?['last_app_open']);
    final hidden = profile?['setup_guide_hidden_at'] != null;
    final reviewed = profile?['reminders_reviewed_at'] != null;

    final property = await _client
        .from('properties')
        .select(HomeColumns.property)
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (property == null) {
      // No home yet: the day-one checklist, not an empty (= "all done") one.
      return HomeSnapshot(
        firstName: firstName,
        now: now,
        setupSteps: SetupStepsService.dayOne(),
        setupHidden: hidden,
        lastAppOpen: lastOpen,
      );
    }
    final propertyId = property['id'] as String;
    final yearBuilt = HomeRowMapper.whole(property['year_built']);

    final results = await Future.wait<Object?>([
      _client.rpc(
        'get_home_score_breakdown',
        params: {'p_property_id': propertyId},
      ), // 0
      _openTasks(propertyId, today), // 1
      _lightTasks(propertyId), // 2
      _completions(propertyId, today), // 3
      _items(
        'systems',
        HomeColumns.system,
        propertyId,
        'replaced_by_system_id',
      ), // 4
      _items(
        'appliances',
        HomeColumns.appliance,
        propertyId,
        'replaced_by_appliance_id',
      ), // 5
      _documents(propertyId), // 6
      _shutoffs(propertyId), // 7
      _insurance(propertyId), // 8
      _projects(propertyId), // 9
      _freezeBanner(), // 10
    ]);

    final score = _score(results[0]);
    final open = _rows(results[1]).map(HomeRowMapper.task).toList();
    final overdue = open.where((t) => t.dueDate.isBefore(today)).toList();
    final comingUp = open.where((t) => !t.dueDate.isBefore(today)).toList();
    final light = _rows(results[2]);
    final completions = _rows(results[3]);
    final systems = _rows(results[4]);
    final appliances = _rows(results[5]);
    final docs = _rows(results[6]);
    final shutoffs = _rows(results[7]);
    final insurance = _rows(results[8]).firstOrNull;
    final projects = _rows(results[9]);

    final complete = [
      for (final s in shutoffs)
        if (s['is_complete'] == true) s['utility_type'] as String,
    ];
    final readings = [
      for (final r in systems)
        (
          r,
          HomeRowMapper.lifespan(
            r,
            'installation_date',
            now,
            yearBuilt: yearBuilt,
          ),
        ),
      for (final r in appliances)
        (r, HomeRowMapper.lifespan(r, 'purchase_date', now)),
    ];
    final counts = HomeCounts(
      systems: systems.length,
      appliances: appliances.length,
      documents: docs.length,
      shutoffsComplete: complete,
      aging: readings.where((x) => x.$2.isAgingOrWorse).length,
      remindersSuggested: light
          .where((t) => t['notifications_enabled'] == true)
          .length,
      systemNames: [for (final r in systems.take(2)) r['name'] as String],
    );

    final season = HomeSeason.of(now);
    final seasonEnd = HomeSeason.endOf(now);
    final seasonal = [
      for (final t in light)
        if (t['season'] == season) t,
    ];
    final seasonDone = seasonal.where((t) {
      final due = HomeRowMapper.date(t['due_date']);
      return t['status'] == 'completed' ||
          t['status'] == 'skipped' ||
          (due != null && due.isAfter(seasonEnd));
    }).length;

    final doneAll = [
      for (final c in completions)
        if (c['maintenance_tasks'] != null &&
            HomeFormat.daysBetween(
                  HomeRowMapper.date(c['completed_date'])!,
                  today,
                ) <=
                _doneDays)
          HomeDoneTask(
            taskId: c['task_id'] as String,
            name:
                (c['maintenance_tasks'] as Map<String, dynamic>)['name']
                    as String,
            completedDate: HomeRowMapper.date(c['completed_date'])!,
          ),
    ];
    final newestDone = completions.isEmpty
        ? null
        : HomeRowMapper.date(completions.first['completed_date']);
    final insuranceEnds = HomeRowMapper.date(insurance?['expiration_date']);

    final insights = InsightsService.build(
      InsightInputs(
        lifespan: [
          for (final x in readings) ?HomeRowMapper.lifespanItem(x.$1, x.$2),
        ],
        expiringDocuments: docs.where((d) {
          final e = HomeRowMapper.date(d['expiration_date']);
          if (e == null) return false;
          final left = HomeFormat.daysBetween(today, e);
          return left >= 0 && left <= InsightsService.documentDays;
        }).length,
        seasonName: season,
        seasonDone: seasonDone,
        seasonTotal: seasonal.length,
        emergScore: score.emerg,
        shutoffsComplete: complete,
        hasTasks: light.isNotEmpty,
        propertyAgeDays: score.propertyAgeDays,
        daysSinceLastCompletion: newestDone == null
            ? null
            : HomeFormat.daysBetween(newestDone, today),
        doneThisWeek: doneAll
            .where(
              (d) => HomeFormat.daysBetween(d.completedDate, today) < _weekDays,
            )
            .length,
        warranties: [
          for (final r in [...systems, ...appliances])
            ?HomeRowMapper.warranty(r, today),
        ],
      ),
    );

    final active = projects
        .where((p) => p['status'] == 'in_progress')
        .firstOrNull;
    final away = _away(
      lastOpen: lastOpen,
      now: now,
      overdue: overdue,
      appliances: [...systems, ...appliances],
      projects: projects,
    );

    return HomeSnapshot(
      firstName: firstName,
      now: now,
      propertyId: propertyId,
      address: property['address_line1'] as String?,
      counts: counts,
      score: score,
      setupSteps: SetupStepsService.build(counts, remindersReviewed: reviewed),
      setupHidden: hidden,
      overdue: overdue,
      upcoming: comingUp.take(_upcomingRows).toList(),
      upcomingCount: comingUp.length,
      done: doneAll.take(_doneRows).toList(),
      doneCount: doneAll.length,
      insights: insights,
      banners: HomeBannersService.build(
        today: today,
        insuranceEnds: insuranceEnds,
        carrier: insurance?['carrier'] as String?,
        shutoffsComplete: complete,
        emergScore: score.emerg,
        freeze: results[10] as HomeBanner?,
      ),
      moreLabel: HomeBannersService.moreLabel(
        today: today,
        insuranceEnds: insuranceEnds,
      ),
      away: away,
      lastAppOpen: lastOpen,
      activeProjectName: active?['name'] as String?,
      activeProjectPercent: HomeRowMapper.projectPercent(
        active?['project_phases'] as List<dynamic>?,
      ),
      seasonName: season,
      seasonTaskCount: seasonal.length - seasonDone,
    );
  }

  HomeScore _score(Object? json) {
    final m = (json as Map).cast<String, dynamic>();
    return HomeScore(
      composite: HomeRowMapper.whole(m['composite']) ?? 0,
      maint: HomeRowMapper.whole(m['maint']) ?? 0,
      docs: HomeRowMapper.whole(m['docs']) ?? 0,
      emerg: HomeRowMapper.whole(m['emerg']) ?? 0,
      trendDelta: HomeRowMapper.whole(m['trend_delta']),
      propertyAgeDays: HomeRowMapper.whole(m['property_age_days']) ?? 1,
      withheld: m['withheld'] as bool? ?? true,
    );
  }

  List<AwayItem> _away({
    required DateTime? lastOpen,
    required DateTime now,
    required List<HomeTask> overdue,
    required List<Map<String, dynamic>> appliances,
    required List<Map<String, dynamic>> projects,
  }) {
    if (lastOpen == null ||
        HomeFormat.daysBetween(lastOpen, now) <=
            HomeStateService.returningAfterDays) {
      return const [];
    }
    final today = HomeFormat.dateOnly(now);
    final since = HomeFormat.dateOnly(lastOpen);
    return AwayService.build(
      lastOpen: lastOpen,
      now: now,
      overdue: overdue,
      warranties: [
        for (final r in appliances)
          ?HomeRowMapper.endedWarranty(r, since, today),
      ],
      projects: [
        for (final p in projects)
          if (p['status'] == 'completed' &&
              HomeRowMapper.date(p['actual_end_date']) != null)
            AwayProject(
              id: p['id'] as String,
              name: p['name'] as String,
              endedOn: HomeRowMapper.date(p['actual_end_date'])!,
              spent: (p['actual_spent'] as num?)?.toDouble(),
              budget: (p['estimated_budget'] as num?)?.toDouble(),
            ),
      ],
    );
  }

  // ── Queries ────────────────────────────────────────────────────────────────

  static DateTime _shift(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static String _day(DateTime d) => d.toIso8601String().split('T')[0];

  Future<List<dynamic>> _openTasks(String propertyId, DateTime today) => _client
      .from('maintenance_tasks')
      .select(HomeColumns.openTask)
      .eq('property_id', propertyId)
      .isFilter('deleted_at', null)
      .eq('notifications_enabled', true)
      .not('status', 'in', '(completed,skipped)')
      .lte('due_date', _day(_shift(today, _comingUpDays)))
      .order('due_date', ascending: true);

  Future<List<dynamic>> _lightTasks(String propertyId) => _client
      .from('maintenance_tasks')
      .select(HomeColumns.taskLight)
      .eq('property_id', propertyId)
      .isFilter('deleted_at', null);

  Future<List<dynamic>> _completions(String propertyId, DateTime today) =>
      _client
          .from('task_completions')
          .select(HomeColumns.completion)
          .eq('property_id', propertyId)
          .gte('completed_date', _day(_shift(today, -_completionDays)))
          .order('completed_date', ascending: false);

  Future<List<dynamic>> _items(
    String table,
    String columns,
    String propertyId,
    String replacedKey,
  ) {
    final q = _client
        .from(table)
        .select(columns)
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null)
        .isFilter(replacedKey, null);
    final filtered = table == 'systems'
        ? q.inFilter('status', _liveSystemStatuses)
        : q;
    return filtered.order('created_at', ascending: true);
  }

  Future<List<dynamic>> _documents(String propertyId) => _client
      .from('documents')
      .select(HomeColumns.document)
      .eq('property_id', propertyId)
      .isFilter('deleted_at', null);

  Future<List<dynamic>> _shutoffs(String propertyId) => _client
      .from('utility_shutoffs')
      .select(HomeColumns.shutoff)
      .eq('property_id', propertyId);

  /// The policy ending last: when even that one has ended, there is no new
  /// policy.
  Future<List<dynamic>> _insurance(String propertyId) => _client
      .from('insurance_info')
      .select(HomeColumns.insurance)
      .eq('property_id', propertyId)
      .isFilter('deleted_at', null)
      .not('expiration_date', 'is', null)
      .order('expiration_date', ascending: false)
      .limit(1);

  Future<List<dynamic>> _projects(String propertyId) => _client
      .from('projects')
      .select(HomeColumns.project)
      .eq('property_id', propertyId)
      .isFilter('deleted_at', null)
      .order('updated_at', ascending: false);

  /// Weather feed for the freeze banner (D8): not built yet, so no banner.
  Future<HomeBanner?> _freezeBanner() async {
    try {
      throw UnimplementedError(
        'freezeWarning() implemented by the Sprint 8 notifications feed',
      );
    } on UnimplementedError {
      return null;
    }
  }

  // ── Writes ─────────────────────────────────────────────────────────────────

  Future<void> _stamp(String column) => _client
      .from('profiles')
      .update({column: _clock().toUtc().toIso8601String()})
      .eq('id', _userId());

  @override
  Future<void> markAppOpened() => _stamp('last_app_open');

  @override
  Future<void> hideSetupGuide() => _stamp('setup_guide_hidden_at');

  @override
  Future<void> markRemindersReviewed() => _stamp('reminders_reviewed_at');
}
