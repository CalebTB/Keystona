import '../models/project.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_step.dart';
import '../providers/project_detail_data_provider.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import 'project_card_view.dart';
import 'project_money.dart';

/// The chip on the summary budget row ("FIXTURES $620 OVER").
class SummaryChip {
  const SummaryChip(this.label, this.tone);
  final String label;
  final StatusTone tone;
}

/// Wording of the detail screen's header and summary card.
class ProjectDetailView {
  const ProjectDetailView({
    required this.eyebrow,
    required this.name,
    required this.meta,
    required this.phases,
    required this.phaseLine,
    required this.endsLabel,
    required this.budget,
    required this.totalText,
    required this.ofText,
    required this.chip,
    required this.leftLine,
  });

  final String eyebrow;
  final String name;
  final String meta;

  /// Null when the project has no phases yet.
  final PhaseBarView? phases;
  final String? phaseLine;
  final String? endsLabel;

  /// Null when there is no money data at all.
  final BudgetLineView? budget;
  final String? totalText;
  final String? ofText;
  final SummaryChip? chip;
  final String? leftLine;

  bool get hasSummary => phases != null || budget != null;

  factory ProjectDetailView.of(ProjectDetailData data, DateTime today) {
    final p = data.project;
    final phaseBar = data.phases.isEmpty
        ? null
        : PhaseBarView.from(project: p, phases: data.phases, today: today);
    final hasBar = phaseBar != null && !phaseBar.isEmpty;

    final summary = data.budget;
    final spent = summary?.spent ?? p.actualSpent;
    final total = (summary?.total ?? 0) > 0
        ? summary!.total
        : (p.estimatedBudget ?? 0);
    final hasBudget = total > 0 || spent > 0;
    final line = hasBudget
        ? BudgetLineView.from(spent: spent, total: total, budget: summary)
        : null;

    return ProjectDetailView(
      eyebrow: _eyebrow(p),
      name: p.name,
      meta: _meta(p, phaseBar),
      phases: hasBar ? phaseBar : null,
      phaseLine: hasBar ? _phaseLine(phaseBar) : null,
      endsLabel: hasBar && phaseBar.currentEnd != null
          ? 'ENDS ${ProjectMoney.shortDate(phaseBar.currentEnd!).toUpperCase()}'
          : null,
      budget: line,
      totalText: hasBudget ? ProjectMoney.whole(spent) : null,
      ofText: total > 0 ? 'of ${ProjectMoney.whole(total)}' : null,
      chip: _chip(summary, total, spent),
      leftLine: hasBudget ? _leftLine(summary, total, spent) : null,
    );
  }

  static String _eyebrow(Project p) {
    final status = ProjectStatusService.statusLabel(p.status).toUpperCase();
    final start = p.actualStartDate;
    if (p.status == 'in_progress' && start != null) {
      return '$status · STARTED ${ProjectMoney.shortDate(start).toUpperCase()}';
    }
    final planned = p.plannedStartDate;
    if (p.status == 'planning' && planned != null) {
      return '$status · STARTS ${ProjectMoney.shortDate(planned).toUpperCase()}';
    }
    return status;
  }

  static String _meta(Project p, PhaseBarView? bar) {
    final parts = [ProjectMeta.line(p)];
    if (p.status == 'in_progress' && bar != null && !bar.isEmpty) {
      parts.add(bar.statusText);
    }
    return parts.join(' · ');
  }

  static String _phaseLine(PhaseBarView bar) {
    if (bar.number == null) return 'All ${bar.total} phases done';
    return 'Phase ${bar.number} of ${bar.total} · ${bar.currentName}';
  }

  static SummaryChip? _chip(ProjectBudgetSummary? s, double total, double spent) {
    final over = s?.overCategories ?? const <CategoryBudgetLine>[];
    if (over.isNotEmpty) {
      final c = over.first;
      final label = BudgetCategories.kitLabel(c.category).toUpperCase();
      return SummaryChip('$label ${ProjectMoney.whole(c.overBy)} OVER', StatusTone.coral);
    }
    if (total > 0 && spent > total) {
      return SummaryChip('${ProjectMoney.whole(spent - total)} OVER', StatusTone.coral);
    }
    return null;
  }

  static String? _leftLine(ProjectBudgetSummary? s, double total, double spent) {
    final parts = <String>[];
    if (total > 0) {
      parts.add(spent > total
          ? '${ProjectMoney.whole(spent - total)} OVER'
          : '${ProjectMoney.whole(total - spent)} LEFT');
    }
    final unpaid = s?.notPaid ?? 0;
    if (unpaid > 0) parts.add('${ProjectMoney.whole(unpaid)} NOT PAID YET');
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

/// The detail screen's Next step card.
class NextStepView {
  const NextStepView({
    required this.title,
    required this.meta,
    required this.chip,
    required this.isStored,
  });

  final String title;
  final String meta;
  final String? chip;

  /// Stored steps can be ticked off; derived ones resolve themselves.
  final bool isStored;

  factory NextStepView.of(NextStep step, DateTime today) {
    final kind = switch (step.kind) {
      NextStepKinds.decision => 'DECISION',
      NextStepKinds.todo => 'TO DO',
      NextStepKinds.missedStart => 'MISSED START',
      NextStepKinds.overduePhase => 'PAST ITS DATE',
      NextStepKinds.balanceDue => 'PAYMENT',
      _ => 'NEXT STEP',
    };
    final due = step.dueDate;
    final days = due == null ? null : ProjectPlanService.daysBetween(today, due);
    final detail = step.detail?.toUpperCase();
    return NextStepView(
      title: step.title,
      meta: [kind, ?detail].join(' · '),
      chip: days == null
          ? null
          : days == 0
              ? 'TODAY'
              : days > 0
                  ? (days == 1 ? '1 DAY' : '$days DAYS')
                  : (days == -1 ? '1 DAY LATE' : '${-days} DAYS LATE'),
      isStored: step.source == NextStepSource.stored,
    );
  }
}
