import '../models/project.dart';
import '../models/project_phase.dart';

/// One phase of a template: name plus its share of the plan amount.
class PlanTemplatePhase {
  const PlanTemplatePhase(this.name, this.sharePercent);
  final String name;

  /// Percent of the plan amount (budget minus cushion); a template sums to 100.
  final int sharePercent;
}

/// Pure planning helpers: phase templates by kind, budget split, dates.
abstract final class ProjectPlanService {
  // ── Templates ────────────────────────────────────────────────────────────

  /// The budget split is a guess from similar projects (kit copy says so).
  static const _templates = <String, List<PlanTemplatePhase>>{
    'renovation': [
      PlanTemplatePhase('Demo & prep', 12),
      PlanTemplatePhase('Rough-in', 20),
      PlanTemplatePhase('Tile & fixtures', 40),
      PlanTemplatePhase('Paint & trim', 13),
      PlanTemplatePhase('Final walkthrough', 15),
    ],
    'repair': [
      PlanTemplatePhase('Get quotes', 10),
      PlanTemplatePhase('Fix it', 70),
      PlanTemplatePhase('Check it works', 20),
    ],
    'upgrade': [
      PlanTemplatePhase('Pick it out', 10),
      PlanTemplatePhase('Install', 75),
      PlanTemplatePhase('Clean up', 15),
    ],
    'outdoor': [
      PlanTemplatePhase('Plan & permit', 10),
      PlanTemplatePhase('Ground work', 30),
      PlanTemplatePhase('Build', 45),
      PlanTemplatePhase('Finish', 15),
    ],
    'other': [
      PlanTemplatePhase('Plan', 15),
      PlanTemplatePhase('Do it', 70),
      PlanTemplatePhase('Wrap up', 15),
    ],
  };

  static List<PlanTemplatePhase> templateFor(String? kind) =>
      _templates[kind] ?? _templates['other']!;

  /// Suggested kind for a `project_type` tile (Bathroom, Kitchen, ...).
  static String kindForType(String projectType) => switch (projectType) {
        'kitchen_remodel' ||
        'bathroom_remodel' ||
        'addition' ||
        'flooring' ||
        'painting' ||
        'general_renovation' =>
          'renovation',
        'deck_build' || 'roofing' || 'landscaping' => 'outdoor',
        'hvac_replacement' || 'plumbing' || 'electrical' => 'upgrade',
        _ => 'other',
      };

  /// The `project_type` stored when the user picked only a kind.
  static String typeForKind(String? kind) => switch (kind) {
        'renovation' => 'general_renovation',
        _ => 'other',
      };

  // ── Budget split ─────────────────────────────────────────────────────────

  /// Cushion (contingency) for a [total] budget: `10` -> 10%.
  static double cushionAmount(double total, int cushionPercent) =>
      _dollars(_cents(total) * cushionPercent / 100);

  /// What is left to plan with after the cushion.
  static double planAmount(double total, int cushionPercent) =>
      _dollars(_cents(total) - _cents(cushionAmount(total, cushionPercent)));

  /// Splits [planAmount] across [template] by share, each rounded to
  /// [roundTo] dollars (default 10); the rounding remainder goes to the
  /// largest share so the parts always add up to the plan amount.
  static List<double> splitBudget(
    double planAmount,
    List<PlanTemplatePhase> template, {
    int roundTo = 10,
  }) {
    if (template.isEmpty) return const [];
    final totalCents = _cents(planAmount);
    final step = roundTo * 100;
    final parts = [
      for (final t in template)
        ((totalCents * t.sharePercent / 100) / step).round() * step,
    ];
    final diff = totalCents - parts.fold<int>(0, (s, v) => s + v);
    var biggest = 0;
    for (var i = 1; i < template.length; i++) {
      if (template[i].sharePercent > template[biggest].sharePercent) biggest = i;
    }
    parts[biggest] += diff;
    return [for (final p in parts) p / 100];
  }

  static int _cents(double v) => (v * 100).round();
  static double _dollars(num cents) => cents.round() / 100;

  /// Drafts for a new project: template names with their budget share and
  /// dates spread over [start]..[end] by share (dates left null when either
  /// is missing).
  static List<NewPhaseDraft> draftPhases({
    required String? kind,
    required double? total,
    int cushionPercent = 0,
    DateTime? start,
    DateTime? end,
  }) {
    final template = templateFor(kind);
    final budgets = total != null && total > 0
        ? splitBudget(planAmount(total, cushionPercent), template)
        : null;
    final spans = start != null && end != null && !end.isBefore(start)
        ? spreadDates(start, end, [for (final t in template) t.sharePercent])
        : null;
    return [
      for (var i = 0; i < template.length; i++)
        NewPhaseDraft(
          name: template[i].name,
          plannedBudget: budgets?[i],
          plannedStartDate: spans?[i].start,
          plannedEndDate: spans?[i].end,
        ),
    ];
  }

  // ── Dates ────────────────────────────────────────────────────────────────

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whole days from [a] to [b] (negative when [b] is earlier).
  static int daysBetween(DateTime a, DateTime b) {
    final x = DateTime.utc(a.year, a.month, a.day);
    final y = DateTime.utc(b.year, b.month, b.day);
    return y.difference(x).inDays;
  }

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Inclusive length of a phase ("6 days"): start and end day both count.
  static int inclusiveDays(DateTime start, DateTime end) =>
      daysBetween(start, end) + 1;

  /// "DAY n": 1 on [start].
  static int dayNumber(DateTime start, DateTime day) =>
      daysBetween(start, day) + 1;

  /// "6 weeks" / "9 days" between a start and a target finish (weeks once
  /// it is 14 days or more, rounded).
  static String durationLabel(DateTime start, DateTime end) {
    final days = daysBetween(start, end);
    if (days < 1) return '1 day';
    if (days < 14) return '$days days';
    final weeks = (days / 7).round();
    return '$weeks weeks';
  }

  /// Splits start..end into consecutive day ranges sized by [shares]; every
  /// range has at least one day (the last ends on [end]).
  static List<({DateTime start, DateTime end})> spreadDates(
    DateTime start,
    DateTime end,
    List<int> shares,
  ) {
    final s = dateOnly(start);
    final total = inclusiveDays(s, dateOnly(end));
    final sum = shares.fold<int>(0, (a, b) => a + b);
    final out = <({DateTime start, DateTime end})>[];
    var cursor = 0;
    var shareSoFar = 0;
    for (var i = 0; i < shares.length; i++) {
      shareSoFar += shares[i];
      var endOffset = i == shares.length - 1
          ? total
          : (total * shareSoFar / sum).round();
      if (endOffset <= cursor) endOffset = cursor + 1;
      if (endOffset > total) endOffset = total;
      final from = addDays(s, cursor.clamp(0, total - 1));
      out.add((start: from, end: addDays(s, endOffset - 1)));
      cursor = endOffset;
    }
    return out;
  }

  /// Phases whose planned dates overlap the next one's ("RUNS INTO ...").
  /// Returns `[earlier, later]` pairs in list order; skipped phases ignored.
  static List<(ProjectPhase, ProjectPhase)> clashes(List<ProjectPhase> phases) {
    final dated = [
      for (final p in phases)
        if (p.status != 'cancelled' &&
            p.plannedStartDate != null &&
            p.plannedEndDate != null)
          p,
    ]..sort((a, b) => a.plannedStartDate!.compareTo(b.plannedStartDate!));
    final result = <(ProjectPhase, ProjectPhase)>[];
    for (var i = 1; i < dated.length; i++) {
      final prev = dated[i - 1];
      final next = dated[i];
      if (dateOnly(next.plannedStartDate!)
          .isBefore(dateOnly(prev.plannedEndDate!))) {
        result.add((prev, next));
      }
    }
    return result;
  }

  /// True when [end] is before [start] (Save is disabled).
  static bool endsBeforeStart(DateTime? start, DateTime? end) =>
      start != null && end != null && dateOnly(end).isBefore(dateOnly(start));

  // ── Labels ───────────────────────────────────────────────────────────────

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "Sep 25" (the kit prints it upper case).
  static String shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// "Aug 31 - Sep 5" (en dash), or one date when both are the same day.
  static String rangeLabel(DateTime start, DateTime end) =>
      daysBetween(start, end) == 0
          ? shortDate(start)
          : '${shortDate(start)} – ${shortDate(end)}';

  /// Target dates of a [Project] (actual end when finished, else planned).
  static DateTime? targetEnd(Project p) => p.actualEndDate ?? p.plannedEndDate;
}
