import '../models/project_overview.dart';
import '../projects_copy.dart';
import '../services/project_status_service.dart';
import 'project_card_view.dart';
import 'project_money.dart';

enum ProjectSort { needsLook, soonestTarget, name }

/// A quiet "Later" row (planning or on hold).
class LaterRowView {
  const LaterRowView({
    required this.id,
    required this.name,
    required this.meta,
    required this.pill,
  });

  final String id;
  final String name;
  final String meta;
  final String pill;
}

/// What the Projects tab shows, computed once from the loaded overviews.
class ProjectsListView {
  const ProjectsListView({
    required this.year,
    required this.yearSpent,
    required this.completedThisYear,
    required this.completedThisYearSpent,
    required this.counts,
    required this.inProgress,
    required this.later,
    required this.finishedNames,
    required this.finishedCount,
    required this.total,
    required this.matchCount,
  });

  final int year;
  final double yearSpent;
  final int completedThisYear;
  final double completedThisYearSpent;
  final ({int inProgress, int behind, int slipping}) counts;
  final List<ProjectCardView> inProgress;
  final List<LaterRowView> later;
  final List<String> finishedNames;
  final int finishedCount;

  /// Projects that count (everything but cancelled), before the search.
  final int total;

  /// Cards and rows left after the search.
  final int matchCount;

  /// The search field appears once a person has this many projects.
  static const searchThreshold = 5;

  /// Names shown on the Finished row.
  static const finishedNamesShown = 4;

  bool get showSearch => total >= searchThreshold;

  bool get hasAny => total > 0;

  /// Nothing in progress, nothing later: only finished projects (or none).
  bool get onlyFinished => inProgress.isEmpty && later.isEmpty;

  factory ProjectsListView.build(
    List<ProjectOverview> all, {
    required DateTime today,
    ProjectSort sort = ProjectSort.needsLook,
    String query = '',
  }) {
    final live = [
      for (final o in all)
        if (o.project.status != 'cancelled') o,
    ];
    final q = query.trim().toLowerCase();
    final matched = q.isEmpty ? live : [for (final o in live) if (_matches(o, q)) o];

    final progress = [
      for (final o in matched)
        if (o.project.status == 'in_progress') o,
    ];
    final cards = [for (final o in progress) ProjectCardView.of(o, today)];
    final rank = {
      for (final o in progress) o.id: _urgency(o, today),
    };
    final order = {for (var i = 0; i < progress.length; i++) progress[i].id: progress[i]};
    cards.sort((a, b) => _compare(a, b, sort, rank, order));

    final later = [
      for (final o in matched)
        if (o.project.status == 'planning' || o.project.status == 'on_hold')
          _laterRow(o),
    ];
    final finished = [
      for (final o in matched)
        if (o.project.status == 'completed') o,
    ]..sort((a, b) => (b.project.actualEndDate ?? b.project.updatedAt)
        .compareTo(a.project.actualEndDate ?? a.project.updatedAt));

    final year = ProjectStatusService.yearSummary(
      [for (final o in live) o.project],
      today.year,
    );
    return ProjectsListView(
      year: today.year,
      yearSpent: year.spent,
      completedThisYear: year.completed,
      completedThisYearSpent: year.completedSpent,
      counts: ProjectStatusService.counts(live, today),
      inProgress: cards,
      later: later,
      finishedNames: [
        for (final o in finished.take(finishedNamesShown)) o.project.name,
      ],
      finishedCount: finished.length,
      total: live.length,
      matchCount: cards.length + later.length + finished.length,
    );
  }

  static bool _matches(ProjectOverview o, String q) =>
      o.project.name.toLowerCase().contains(q) ||
      o.contractorNames.any((n) => n.toLowerCase().contains(q));

  /// behind 3, slipping 2, a category over budget 1, else 0.
  static int _urgency(ProjectOverview o, DateTime today) {
    final s = ProjectStatusService.schedule(
      project: o.project,
      phases: o.phases,
      today: today,
    );
    if (s.status == ScheduleStatus.behind) return 3;
    if (s.status == ScheduleStatus.slipping) return 2;
    final over = o.budget?.isOver ?? false;
    final categoryOver = o.budget?.overCategories.isNotEmpty ?? false;
    return over || categoryOver ? 1 : 0;
  }

  static int _compare(
    ProjectCardView a,
    ProjectCardView b,
    ProjectSort sort,
    Map<String, int> rank,
    Map<String, ProjectOverview> byId,
  ) {
    final pa = byId[a.id]!.project;
    final pb = byId[b.id]!.project;
    switch (sort) {
      case ProjectSort.name:
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      case ProjectSort.soonestTarget:
        final ea = pa.plannedEndDate;
        final eb = pb.plannedEndDate;
        if (ea == null || eb == null) {
          return ea == null ? (eb == null ? 0 : 1) : -1;
        }
        return ea.compareTo(eb);
      case ProjectSort.needsLook:
        final c = rank[b.id]!.compareTo(rank[a.id]!);
        return c != 0 ? c : pb.updatedAt.compareTo(pa.updatedAt);
    }
  }

  static LaterRowView _laterRow(ProjectOverview o) {
    final p = o.project;
    final spent = o.budget?.spent ?? p.actualSpent;
    final budget = o.budget?.total ?? p.estimatedBudget ?? 0;
    if (p.status == 'on_hold') {
      return LaterRowView(
        id: o.id,
        name: p.name,
        meta: [
          'PAUSED SINCE ${ProjectMoney.shortDate(p.updatedAt).toUpperCase()}',
          '${ProjectMoney.whole(spent)} SPENT',
        ].join(' · '),
        pill: 'ON HOLD',
      );
    }
    return LaterRowView(
      id: o.id,
      name: p.name,
      meta: [
        if (p.plannedStartDate != null)
          ProjectMoney.monthYear(p.plannedStartDate!).toUpperCase(),
        ProjectMeta.workWords(p.workType),
        if (budget > 0) ProjectMoney.whole(budget),
      ].join(' · '),
      pill: 'PLANNING',
    );
  }

  String get eyebrow => yearSpent > 0
      ? ProjectsCopy.yearEyebrow(year, ProjectMoney.whole(yearSpent))
      : '$year';

  String get subtitle => ProjectsCopy.headerSub(
        inProgress: counts.inProgress,
        behind: counts.behind,
        slipping: counts.slipping,
      );
}
