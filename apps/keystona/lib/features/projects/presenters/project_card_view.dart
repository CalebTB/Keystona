import '../models/project.dart';
import '../models/project_budget_summary.dart';
import '../models/project_budget_item.dart';
import '../models/project_overview.dart';
import '../models/project_phase.dart';
import '../services/project_budget_service.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import 'project_money.dart';

/// How one segment of the phase bar is drawn.
enum SegmentFill { done, current, future }

class PhaseSegment {
  const PhaseSegment(this.fill, {this.fraction = 0});
  final SegmentFill fill;

  /// Filled share of the current segment (0-1).
  final double fraction;
}

/// Wording for the phase bar of a project: the segments, "PHASE 3/5" and the
/// schedule words. Shared by the list card, the detail summary and the
/// empty-state example.
class PhaseBarView {
  const PhaseBarView({
    required this.segments,
    required this.number,
    required this.total,
    required this.currentName,
    required this.standing,
    this.currentEnd,
  });

  final List<PhaseSegment> segments;

  /// 1-based number of the current phase; null when all are done.
  final int? number;
  final int total;
  final String? currentName;
  final ScheduleStanding standing;
  final DateTime? currentEnd;

  bool get isEmpty => segments.isEmpty;

  String get statusText =>
      ProjectStatusService.scheduleLabel(standing).toUpperCase();

  StatusTone get tone => ProjectStatusService.scheduleTone(standing);

  factory PhaseBarView.of(ProjectOverview o, DateTime today) =>
      PhaseBarView.from(project: o.project, phases: o.phases, today: today);

  factory PhaseBarView.from({
    required Project project,
    required List<ProjectPhase> phases,
    required DateTime today,
  }) {
    final list = ProjectStatusService.counted(phases);
    final current = ProjectStatusService.currentPhase(list);
    final standing = ProjectStatusService.schedule(
      project: project,
      phases: list,
      today: today,
    );
    final segments = <PhaseSegment>[];
    for (final p in list) {
      if (p.status == 'completed') {
        segments.add(const PhaseSegment(SegmentFill.done));
      } else if (current != null && p.id == current.id) {
        segments.add(PhaseSegment(
          SegmentFill.current,
          fraction: _elapsed(p.plannedStartDate, p.plannedEndDate, today),
        ));
      } else {
        segments.add(const PhaseSegment(SegmentFill.future));
      }
    }
    return PhaseBarView(
      segments: segments,
      number: ProjectStatusService.currentPhaseNumber(list),
      total: list.length,
      currentName: current?.name,
      standing: standing,
      currentEnd: current?.plannedEndDate,
    );
  }

  /// Share of the phase's dates already used; half when it has no dates.
  static double _elapsed(DateTime? start, DateTime? end, DateTime today) {
    if (start == null || end == null) return 0.5;
    final total = ProjectPlanService.inclusiveDays(start, end);
    if (total <= 0) return 0.5;
    final used = ProjectPlanService.daysBetween(start, today) + 1;
    return (used / total).clamp(0.1, 0.9);
  }
}

/// The budget line of a card or summary: what was spent, the bar and the
/// words ("OF $5,400", "$160 LEFT", "$620 OVER", a category chip).
class BudgetLineView {
  const BudgetLineView({
    required this.spentText,
    required this.fraction,
    required this.tone,
    required this.text,
    this.overChip,
  });

  final String spentText;

  /// Bar fill (0-1); null without a total (no bar).
  final double? fraction;
  final StatusTone tone;

  /// Right-hand words; null when [overChip] replaces them.
  final String? text;

  /// "FIXTURES OVER" for a category over its plan.
  final String? overChip;

  factory BudgetLineView.of(ProjectOverview o) {
    final budget = o.budget;
    final spent = budget?.spent ?? o.project.actualSpent;
    final total = (budget?.total ?? 0) > 0
        ? budget!.total
        : (o.project.estimatedBudget ?? 0);
    return BudgetLineView.from(spent: spent, total: total, budget: budget);
  }

  factory BudgetLineView.from({
    required double spent,
    required double total,
    ProjectBudgetSummary? budget,
    bool finished = false,
  }) {
    final spentText = ProjectMoney.whole(spent);
    if (total <= 0) {
      return BudgetLineView(
        spentText: spentText,
        fraction: null,
        tone: StatusTone.neutral,
        text: 'SPENT',
      );
    }
    final tone = ProjectBudgetService.toneFor(
      spent: spent,
      planned: total,
      finished: finished,
    );
    final fraction = (spent / total).clamp(0.0, 1.0);
    final over = budget?.overCategories ?? const <CategoryBudgetLine>[];
    String? chip;
    if (over.isNotEmpty) {
      chip = '${BudgetCategories.kitLabel(over.first.category).toUpperCase()} OVER';
    }
    final words = switch (tone) {
      BudgetTone.over => '${ProjectMoney.whole(spent - total)} OVER',
      BudgetTone.watch => '${ProjectMoney.whole(total - spent)} LEFT',
      BudgetTone.saved => 'SAVED ${ProjectMoney.whole(total - spent)}',
      _ => 'OF ${ProjectMoney.whole(total)}',
    };
    return BudgetLineView(
      spentText: spentText,
      fraction: fraction,
      tone: _toneOf(tone),
      text: chip != null && tone != BudgetTone.over ? null : words,
      overChip: chip,
    );
  }

  static StatusTone _toneOf(BudgetTone t) => switch (t) {
        BudgetTone.onTrack => StatusTone.cobalt,
        BudgetTone.watch => StatusTone.amber,
        BudgetTone.over => StatusTone.coral,
        BudgetTone.saved => StatusTone.lime,
        BudgetTone.none => StatusTone.neutral,
      };
}

/// One in-progress card on the Projects tab.
class ProjectCardView {
  const ProjectCardView({
    required this.id,
    required this.name,
    required this.meta,
    required this.phases,
    required this.budget,
    this.coverUrl,
  });

  final String id;
  final String name;
  final String meta;
  final PhaseBarView phases;
  final BudgetLineView budget;
  final String? coverUrl;

  factory ProjectCardView.of(ProjectOverview o, DateTime today) =>
      ProjectCardView(
        id: o.id,
        name: o.project.name,
        meta: ProjectMeta.line(o.project),
        phases: PhaseBarView.of(o, today),
        budget: BudgetLineView.of(o),
        coverUrl: o.coverUrl,
      );
}

/// The mono "CONTRACTOR · TARGET OCT 31" lines.
abstract final class ProjectMeta {
  static String workWords(String workType) => switch (workType) {
        'contractor' => 'CONTRACTOR',
        'mixed' => 'CONTRACTOR + DIY',
        _ => 'DIY',
      };

  /// "CONTRACTOR · TARGET OCT 31".
  static String line(Project p) {
    final end = ProjectPlanService.targetEnd(p);
    return [
      workWords(p.workType),
      if (end != null) 'TARGET ${ProjectMoney.shortDate(end).toUpperCase()}',
    ].join(' · ');
  }
}
