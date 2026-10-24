import '../models/project.dart';
import '../models/project_overview.dart';
import '../models/project_payment.dart';
import '../models/project_phase.dart';
import '../models/project_step.dart';
import 'project_plan_service.dart';

/// Color family of a status; the UI maps it to Aurora colors and always adds
/// words.
enum StatusTone { cobalt, amber, coral, lime, neutral }

enum ScheduleStatus { notStarted, onTrack, slipping, behind, complete }

/// Where a project stands against its dates.
class ScheduleStanding {
  const ScheduleStanding(this.status, {this.daysLate = 0});
  final ScheduleStatus status;

  /// Days past the phase date (slipping 1-7, behind 8+); 0 otherwise.
  final int daysLate;
}

/// Pure status rules: schedule standing, phase machine, finish offer, year
/// totals, derived next steps.
abstract final class ProjectStatusService {
  // ── Phases ───────────────────────────────────────────────────────────────

  /// Live phases in `sort_order`.
  static List<ProjectPhase> live(List<ProjectPhase> phases) => [
        for (final p in phases)
          if (p.deletedAt == null) p,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// Phases that count toward "Phase 3 of 5" (skipped ones leave the bar).
  static List<ProjectPhase> counted(List<ProjectPhase> phases) => [
        for (final p in live(phases))
          if (p.status != 'cancelled') p,
      ];

  /// The "Now" phase: the first in progress, else the first still planned.
  static ProjectPhase? currentPhase(List<ProjectPhase> phases) {
    final list = counted(phases);
    for (final p in list) {
      if (p.status == 'in_progress' || p.status == 'on_hold') return p;
    }
    for (final p in list) {
      if (p.status == 'planning') return p;
    }
    return null;
  }

  /// 1-based position of the current phase among counted phases.
  static int? currentPhaseNumber(List<ProjectPhase> phases) {
    final current = currentPhase(phases);
    if (current == null) return null;
    return counted(phases).indexWhere((p) => p.id == current.id) + 1;
  }

  static int doneCount(List<ProjectPhase> phases) =>
      counted(phases).where((p) => p.status == 'completed').length;

  /// Kit status machine of PhaseEdit: which statuses may be picked from
  /// [current] (Planned / Active / Done / Skip = planning / in_progress /
  /// completed / cancelled).
  static List<String> allowedPhaseStatuses(String current) => switch (current) {
        'in_progress' => ['in_progress', 'completed', 'cancelled'],
        'planning' => ['planning', 'in_progress', 'cancelled'],
        'completed' => ['completed', 'in_progress'],
        'cancelled' => ['cancelled', 'planning'],
        'on_hold' => ['on_hold', 'in_progress', 'completed', 'cancelled'],
        _ => [current],
      };

  /// Kit word for a phase status.
  static String phaseWord(String status) => switch (status) {
        'planning' => 'Planned',
        'in_progress' => 'Active',
        'completed' => 'Done',
        'cancelled' => 'Skip',
        'on_hold' => 'On hold',
        _ => status,
      };

  /// D6: offer "Mark project finished" when every non-skipped phase is done
  /// (and there is at least one) on a project that is not finished yet.
  static bool canOfferFinish(Project project, List<ProjectPhase> phases) {
    if (project.status == 'completed' || project.status == 'cancelled') {
      return false;
    }
    final list = counted(phases);
    return list.isNotEmpty && list.every((p) => p.status == 'completed');
  }

  // ── Schedule ─────────────────────────────────────────────────────────────

  /// On track until the current phase runs past its end date (or its start
  /// date passed without starting). 1-7 days = slipping, 8+ = behind.
  static ScheduleStanding schedule({
    required Project project,
    required List<ProjectPhase> phases,
    required DateTime today,
  }) {
    if (project.status == 'completed') {
      return const ScheduleStanding(ScheduleStatus.complete);
    }
    if (project.status == 'planning' ||
        project.status == 'on_hold' ||
        project.status == 'cancelled') {
      return const ScheduleStanding(ScheduleStatus.notStarted);
    }
    final all = counted(phases);
    if (all.isNotEmpty && all.every((p) => p.status == 'completed')) {
      return const ScheduleStanding(ScheduleStatus.complete);
    }
    final now = ProjectPlanService.dateOnly(today);
    final current = currentPhase(phases);
    var late = 0;
    if (current != null) {
      final end = current.plannedEndDate;
      if (end != null) {
        late = ProjectPlanService.daysBetween(end, now);
      }
      final start = current.plannedStartDate;
      if (current.status == 'planning' && start != null) {
        final missed = ProjectPlanService.daysBetween(start, now);
        if (missed > late) late = missed;
      }
    } else if (project.plannedEndDate != null) {
      late = ProjectPlanService.daysBetween(project.plannedEndDate!, now);
    }
    if (late <= 0) return const ScheduleStanding(ScheduleStatus.onTrack);
    return ScheduleStanding(
      late >= 8 ? ScheduleStatus.behind : ScheduleStatus.slipping,
      daysLate: late,
    );
  }

  /// "On track" / "9 days behind" / "Done" / "Not started" (the kit prints
  /// it upper case). Slipping uses the same words as behind.
  static String scheduleLabel(ScheduleStanding s) => switch (s.status) {
        ScheduleStatus.onTrack => 'On track',
        ScheduleStatus.complete => 'Done',
        ScheduleStatus.notStarted => 'Not started',
        ScheduleStatus.slipping ||
        ScheduleStatus.behind =>
          '${s.daysLate} ${s.daysLate == 1 ? 'day' : 'days'} behind',
      };

  static StatusTone scheduleTone(ScheduleStanding s) => switch (s.status) {
        ScheduleStatus.onTrack => StatusTone.cobalt,
        ScheduleStatus.slipping => StatusTone.amber,
        ScheduleStatus.behind => StatusTone.coral,
        ScheduleStatus.complete => StatusTone.lime,
        ScheduleStatus.notStarted => StatusTone.neutral,
      };

  /// "In progress" / "On hold" ... for the eyebrow and the Later pills.
  static String statusLabel(String status) => switch (status) {
        'planning' => 'Planning',
        'in_progress' => 'In progress',
        'on_hold' => 'On hold',
        'completed' => 'Completed',
        'cancelled' => 'Cancelled',
        _ => 'Unknown',
      };

  static StatusTone statusTone(String status) => switch (status) {
        'in_progress' => StatusTone.cobalt,
        'completed' => StatusTone.lime,
        _ => StatusTone.neutral,
      };

  /// Header counts "4 in progress - 1 behind - 1 slipping".
  static ({int inProgress, int behind, int slipping}) counts(
    List<ProjectOverview> overviews,
    DateTime today,
  ) {
    var inProgress = 0, behind = 0, slipping = 0;
    for (final o in overviews) {
      if (o.project.status != 'in_progress') continue;
      inProgress++;
      final s = schedule(project: o.project, phases: o.phases, today: today);
      if (s.status == ScheduleStatus.behind) behind++;
      if (s.status == ScheduleStatus.slipping) slipping++;
    }
    return (inProgress: inProgress, behind: behind, slipping: slipping);
  }

  /// "2026 - $25,220 spent" and "6 projects completed this year - $9,250".
  /// A project belongs to the year of its finish (completed) or of its
  /// start / plan / creation otherwise; cancelled projects are left out.
  static ({int completed, double completedSpent, double spent}) yearSummary(
    List<Project> projects,
    int year,
  ) {
    var completed = 0;
    var completedCents = 0;
    var spentCents = 0;
    for (final p in projects) {
      if (p.status == 'cancelled' || p.deletedAt != null) continue;
      final basis = p.status == 'completed'
          ? (p.actualEndDate ?? p.updatedAt)
          : (p.actualStartDate ?? p.plannedStartDate ?? p.createdAt);
      if (basis.year != year) continue;
      final cents = (p.actualSpent * 100).round();
      spentCents += cents;
      if (p.status == 'completed') {
        completed++;
        completedCents += cents;
      }
    }
    return (
      completed: completed,
      completedSpent: completedCents / 100,
      spent: spentCents / 100,
    );
  }

  // ── Next steps ───────────────────────────────────────────────────────────

  /// Steps derived from a project's data (never stored): a phase that missed
  /// its start, a phase past its end, a contractor payment due within a week.
  /// [contractorNames] maps `project_contractors.id` to a display name.
  static List<NextStep> deriveSteps({
    required Project project,
    required List<ProjectPhase> phases,
    required DateTime today,
    List<ProjectPayment> payments = const [],
    Map<String, String> contractorNames = const {},
  }) {
    if (project.status != 'in_progress') return const [];
    final now = ProjectPlanService.dateOnly(today);
    final steps = <NextStep>[];
    for (final p in counted(phases)) {
      final start = p.plannedStartDate;
      final end = p.plannedEndDate;
      if (p.status == 'planning' &&
          start != null &&
          ProjectPlanService.daysBetween(start, now) > 0) {
        final late = ProjectPlanService.daysBetween(start, now);
        steps.add(NextStep(
          source: NextStepSource.derived,
          kind: NextStepKinds.missedStart,
          key: '${NextStepKinds.missedStart}:${p.id}',
          title: 'Reschedule ${p.name}',
          detail: 'It was due to start ${ProjectPlanService.shortDate(start)}.',
          projectId: project.id,
          projectName: project.name,
          phaseId: p.id,
          dueDate: start,
          urgency: 80 + late.clamp(0, 19),
        ));
      } else if (p.status == 'in_progress' &&
          end != null &&
          ProjectPlanService.daysBetween(end, now) > 0) {
        final late = ProjectPlanService.daysBetween(end, now);
        steps.add(NextStep(
          source: NextStepSource.derived,
          kind: NextStepKinds.overduePhase,
          key: '${NextStepKinds.overduePhase}:${p.id}',
          title: 'Finish ${p.name} or move its date',
          detail: 'It was due ${ProjectPlanService.shortDate(end)}.',
          projectId: project.id,
          projectName: project.name,
          phaseId: p.id,
          dueDate: end,
          urgency: 70 + late.clamp(0, 9),
        ));
      }
    }
    for (final pay in payments) {
      final due = pay.dueOn;
      if (pay.isPaid || due == null) continue;
      final days = ProjectPlanService.daysBetween(now, due);
      if (days > 7) continue;
      final who = contractorNames[pay.projectContractorId];
      steps.add(NextStep(
        source: NextStepSource.derived,
        kind: NextStepKinds.balanceDue,
        key: '${NextStepKinds.balanceDue}:${pay.id}',
        title: who == null ? 'Pay ${pay.label}' : 'Pay $who: ${pay.label}',
        detail: days < 0
            ? 'It was due ${ProjectPlanService.shortDate(due)}.'
            : 'Due ${ProjectPlanService.shortDate(due)}.',
        projectId: project.id,
        projectName: project.name,
        dueDate: due,
        urgency: 60 + (7 - days).clamp(0, 20),
      ));
    }
    return steps;
  }

  /// A stored step as a [NextStep]. Open decisions rank above to-dos; an
  /// earlier due date ranks higher.
  static NextStep fromStored(
    ProjectStep step, {
    required String projectName,
    required DateTime today,
  }) {
    final due = step.dueDate;
    final days = due == null
        ? null
        : ProjectPlanService.daysBetween(today, due);
    return NextStep(
      source: NextStepSource.stored,
      kind: step.kind,
      key: step.id,
      stepId: step.id,
      title: step.title,
      projectId: step.projectId,
      projectName: projectName,
      phaseId: step.phaseId,
      contactId: step.contactId,
      dueDate: due,
      urgency: 40 +
          (step.kind == 'decision' ? 5 : 0) +
          (days == null ? 0 : (14 - days).clamp(0, 14)),
    );
  }

  /// Most urgent first (ties: earlier due date).
  static List<NextStep> rank(Iterable<NextStep> steps) => [...steps]
    ..sort((a, b) {
      final c = b.urgency.compareTo(a.urgency);
      if (c != 0) return c;
      if (a.dueDate == null || b.dueDate == null) {
        return a.dueDate == null ? (b.dueDate == null ? 0 : 1) : -1;
      }
      return a.dueDate!.compareTo(b.dueDate!);
    });
}
