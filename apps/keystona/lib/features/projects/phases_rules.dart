import 'models/project_phase.dart';
import 'phases_copy.dart';
import 'services/project_plan_service.dart';
import 'services/project_status_service.dart';

/// Color family of a phase's money line / bar. The UI maps it to Aurora colors.
enum PhaseTone { cobalt, amber, coral, olive, quiet }

/// Money line under a phase name: text, tone and how full the bar is.
class PhaseMoney {
  const PhaseMoney({
    required this.line,
    required this.tone,
    required this.fraction,
  });

  final String line;
  final PhaseTone tone;

  /// 0..1 fill of the bar.
  final double fraction;
}

/// Budget use of one phase while editing it.
class PhaseBudgetUse {
  const PhaseBudgetUse({
    required this.fraction,
    required this.tone,
    required this.percent,
    required this.left,
  });

  final double fraction;
  final PhaseTone tone;
  final int percent;

  /// Plan minus spent; negative when over.
  final double left;
}

/// The chip of the overview card ("$1,500 UNASSIGNED").
class PhasePlanChip {
  const PhasePlanChip(this.text, this.tone);
  final String text;

  /// quiet = still money to hand out, coral = over, olive = all assigned.
  final PhaseTone tone;
}

/// The live line under the schedule fields of PhaseEdit.
class PhaseScheduleHelp {
  const PhaseScheduleHelp(this.text, this.tone);
  final String text;

  /// quiet = fine, amber = runs into the next phase, coral = invalid.
  final PhaseTone tone;
  bool get invalid => tone == PhaseTone.coral;
}

/// Pure display rules of the phase screens (no Flutter).
abstract final class PhasesRules {
  // ── Money ────────────────────────────────────────────────────────────────

  /// "$1,200" (cents only when there are some).
  static String money(double value) {
    final cents = (value * 100).round();
    final abs = cents.abs();
    final grouped = (abs ~/ 100).toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    final rest = abs % 100;
    final tail = rest == 0 ? '' : '.${rest.toString().padLeft(2, '0')}';
    return '${cents < 0 ? '-' : ''}\$$grouped$tail';
  }

  /// The money line of a phase, or null when nothing is planned or spent.
  static PhaseMoney? phaseMoney(ProjectPhase phase, double spent) {
    final plan = phase.plannedBudget ?? 0;
    if (plan <= 0 && spent <= 0) return null;
    final spentCents = (spent * 100).round();
    final planCents = (plan * 100).round();
    final done = phase.status == 'completed';
    final over = planCents <= 0 ? spentCents > 0 : spentCents > planCents;
    final ratio = planCents <= 0 ? (spentCents > 0 ? 2.0 : 0.0) : spentCents / planCents;
    final tone = over
        ? PhaseTone.coral
        : done
            ? PhaseTone.olive
            : ratio >= 0.8
                ? PhaseTone.amber
                : PhaseTone.cobalt;
    final String line;
    if (spentCents <= 0) {
      line = '${money(plan)} planned';
    } else if (done && !over && planCents > 0) {
      final under = (planCents - spentCents) / 100;
      line = under == 0
          ? '${money(spent)} · on budget'
          : '${money(spent)} · ${money(under)} under';
    } else if (planCents > 0) {
      line = '${money(spent)} of ${money(plan)}';
    } else {
      line = PhasesCopy.spent(money(spent));
    }
    return PhaseMoney(line: line, tone: tone, fraction: ratio.clamp(0.0, 1.0));
  }

  /// How much of [plan] is used by [spent] (PhaseEdit's bar and sentence).
  static PhaseBudgetUse budgetUse(double plan, double spent) {
    final ratio = plan > 0 ? spent / plan : (spent > 0 ? 2.0 : 0.0);
    final tone = ratio > 1
        ? PhaseTone.coral
        : ratio >= 0.8
            ? PhaseTone.amber
            : PhaseTone.cobalt;
    return PhaseBudgetUse(
      fraction: ratio.clamp(0.0, 1.0),
      tone: tone,
      percent: (ratio * 100).round(),
      left: plan - spent,
    );
  }

  /// Money handed to phases (skipped phases do not count).
  static double plannedTotal(List<ProjectPhase> phases) => [
        for (final p in ProjectStatusService.counted(phases)) p.plannedBudget ?? 0,
      ].fold<double>(0, (a, b) => a + b);

  static PhasePlanChip planChip(double planned, double budget) {
    final left = ((budget - planned) * 100).round() / 100;
    if (left > 0) return PhasePlanChip(PhasesCopy.unassigned(money(left)), PhaseTone.quiet);
    if (left < 0) return PhasePlanChip(PhasesCopy.overPlan(money(-left)), PhaseTone.coral);
    return const PhasePlanChip(PhasesCopy.allAssigned, PhaseTone.olive);
  }

  // ── Numbers and dates ────────────────────────────────────────────────────

  /// "01", "02" ... for counted phases; null for a skipped one.
  static Map<String, String?> numbers(List<ProjectPhase> phases) {
    var n = 0;
    return {
      for (final p in phases)
        p.id: p.status == 'cancelled'
            ? null
            : (++n).toString().padLeft(2, '0'),
    };
  }

  /// "AUG 31 – SEP 5 · 6 DAYS", "NOV 6" or "NOT SCHEDULED YET".
  static String datesLine(ProjectPhase p) {
    final start = p.plannedStartDate;
    final end = p.plannedEndDate;
    if (start == null && end == null) return PhasesCopy.notScheduled;
    if (start == null || end == null) {
      return ProjectPlanService.shortDate(start ?? end!).toUpperCase();
    }
    if (ProjectPlanService.daysBetween(start, end) == 0) {
      return ProjectPlanService.shortDate(start).toUpperCase();
    }
    final days = ProjectPlanService.inclusiveDays(start, end);
    return '${ProjectPlanService.rangeLabel(start, end).toUpperCase()} · '
        '${PhasesCopy.daysOnly(days)}';
  }

  /// "Phase 3 of 5 · Tile & fixtures" / "2 of 5 done" / "All 5 phases done".
  static String summaryTitle(List<ProjectPhase> phases) {
    final list = ProjectStatusService.counted(phases);
    ProjectPhase? active;
    for (final p in list) {
      if (p.status == 'in_progress' || p.status == 'on_hold') {
        active = p;
        break;
      }
    }
    if (active != null) {
      return PhasesCopy.current(list.indexOf(active) + 1, list.length, active.name);
    }
    final done = ProjectStatusService.doneCount(phases);
    if (list.isNotEmpty && done == list.length) return PhasesCopy.allDone(list.length);
    return PhasesCopy.doneOf(done, list.length);
  }

  /// "AUG 31 → NOV 6" over the dated, counted phases; empty when none.
  static String summaryRange(List<ProjectPhase> phases) {
    final dated = [
      for (final p in ProjectStatusService.counted(phases))
        if (p.plannedStartDate != null && p.plannedEndDate != null) p,
    ];
    if (dated.isEmpty) return '';
    final from = ProjectPlanService.shortDate(dated.first.plannedStartDate!);
    final to = ProjectPlanService.shortDate(dated.last.plannedEndDate!);
    return '$from → $to'.toUpperCase();
  }

  // ── Notes ────────────────────────────────────────────────────────────────

  /// Note under the list: first order-vs-dates mismatch, else first overlap.
  static String? clashNote(List<ProjectPhase> phases) {
    final dated = [
      for (final p in ProjectStatusService.counted(phases))
        if (p.plannedStartDate != null) p,
    ];
    for (var i = 1; i < dated.length; i++) {
      if (dated[i].plannedStartDate!.isBefore(dated[i - 1].plannedStartDate!)) {
        return PhasesCopy.orderClash(dated[i - 1].name, dated[i].name);
      }
    }
    final overlaps = ProjectPlanService.clashes(phases);
    if (overlaps.isEmpty) return null;
    return PhasesCopy.overlapClash(overlaps.first.$1.name, overlaps.first.$2.name);
  }

  /// The phase after [phaseId] in list order that has a planned start.
  static ProjectPhase? nextDated(List<ProjectPhase> phases, String? phaseId) {
    if (phaseId == null) return null;
    final list = ProjectStatusService.counted(phases);
    final i = list.indexWhere((p) => p.id == phaseId);
    if (i < 0) return null;
    for (var j = i + 1; j < list.length; j++) {
      if (list[j].plannedStartDate != null) return list[j];
    }
    return null;
  }

  /// The line under STARTS / ENDS of PhaseEdit; null while a date is empty.
  static PhaseScheduleHelp? scheduleHelp({
    required List<ProjectPhase> phases,
    required String? phaseId,
    required DateTime? start,
    required DateTime? end,
  }) {
    if (start == null || end == null) return null;
    if (ProjectPlanService.endsBeforeStart(start, end)) {
      return const PhaseScheduleHelp(PhasesCopy.endsBeforeStart, PhaseTone.coral);
    }
    final days = ProjectPlanService.inclusiveDays(start, end);
    final next = nextDated(phases, phaseId);
    if (next == null) {
      return PhaseScheduleHelp(PhasesCopy.daysOnly(days), PhaseTone.quiet);
    }
    final nextStart = ProjectPlanService.shortDate(next.plannedStartDate!).toUpperCase();
    final name = next.name.toUpperCase();
    final runsInto =
        next.plannedStartDate!.isBefore(ProjectPlanService.dateOnly(end));
    return runsInto
        ? PhaseScheduleHelp(PhasesCopy.daysRunsInto(days, name, nextStart), PhaseTone.amber)
        : PhaseScheduleHelp(PhasesCopy.daysThenNext(days, name, nextStart), PhaseTone.quiet);
  }

  // ── Status ───────────────────────────────────────────────────────────────

  /// True when every counted phase is done (the finish offer of ProjectDetail).
  static bool allCountedDone(List<ProjectPhase> phases) {
    final list = ProjectStatusService.counted(phases);
    return list.isNotEmpty && list.every((p) => p.status == 'completed');
  }

  /// The other phase that is still running when [phaseId] becomes active.
  static ProjectPhase? otherActive(List<ProjectPhase> phases, String phaseId) {
    for (final p in ProjectStatusService.counted(phases)) {
      if (p.id != phaseId && p.status == 'in_progress') return p;
    }
    return null;
  }

  /// Help line under the status options of PhaseEdit.
  static String? statusHelp({
    required String selected,
    required String original,
    required List<ProjectPhase> phases,
    required String? phaseId,
  }) {
    switch (selected) {
      case 'completed':
        final list = ProjectStatusService.counted(phases);
        final i = list.indexWhere((p) => p.id == phaseId);
        String? next;
        if (i >= 0) {
          for (var j = i + 1; j < list.length; j++) {
            if (list[j].status == 'planning') {
              next = list[j].name;
              break;
            }
          }
        }
        return PhasesCopy.helpDone(next);
      case 'cancelled':
        return PhasesCopy.helpSkip;
      case 'in_progress':
        return original == 'planning' ? null : PhasesCopy.helpPlannedOff;
      default:
        return null;
    }
  }

  /// Digits of a typed amount ("6,000" -> 6000); null when empty.
  static double? parseAmount(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
}
