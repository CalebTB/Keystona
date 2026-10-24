import '../models/project.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_contractor.dart';
import '../projects_copy.dart';
import '../providers/project_detail_data_provider.dart';
import '../services/project_budget_service.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import 'project_money.dart';

/// One of the three stat cards on the finished screen.
class DoneStat {
  const DoneStat(this.value, this.caption, this.tone);
  final String value;
  final String caption;
  final StatusTone tone;
}

/// A line of "where the money went".
class DoneMoneyRow {
  const DoneMoneyRow({
    required this.name,
    required this.amountText,
    required this.fraction,
    required this.tone,
  });

  final String name;
  final String amountText;

  /// Null without a planned amount (no bar).
  final double? fraction;
  final StatusTone tone;
}

/// A person or company that worked on the project.
class DoneWorker {
  const DoneWorker({
    required this.initials,
    required this.name,
    required this.meta,
    this.rating,
  });

  final String initials;
  final String name;
  final String meta;
  final int? rating;
}

/// Wording of the finished screen.
class ProjectDoneView {
  const ProjectDoneView({
    required this.eyebrow,
    required this.name,
    required this.bannerTitle,
    required this.photosLabel,
    required this.stats,
    required this.money,
    required this.workers,
    required this.nextTime,
  });

  final String eyebrow;
  final String name;
  final String bannerTitle;
  final String photosLabel;
  final List<DoneStat> stats;
  final List<DoneMoneyRow> money;
  final List<DoneWorker> workers;
  final String? nextTime;

  factory ProjectDoneView.of(ProjectDoneData data) {
    final p = data.project;
    final spent = data.budget?.spent ?? p.actualSpent;
    final total = (data.budget?.total ?? 0) > 0
        ? data.budget!.total
        : (p.estimatedBudget ?? 0);
    final end = p.actualEndDate ?? p.updatedAt;
    final start = _start(p);
    final note = p.nextTimeNotes?.trim();
    return ProjectDoneView(
      eyebrow: ProjectsCopy.finishedEyebrow(
        ProjectMoney.fullDate(end).toUpperCase(),
        start == null || end.isBefore(start)
            ? null
            : ProjectPlanService.durationLabel(start, end).toUpperCase(),
      ),
      name: p.name,
      bannerTitle: _banner(spent, total),
      photosLabel: ProjectsCopy.tabWithCount(
        ProjectsCopy.photosTab,
        data.photoCount == null || data.photoCount == 0 ? null : data.photoCount,
      ),
      stats: [
        _moneyStat(spent, total),
        _timeStat(p, start, end),
        _phaseStat(data),
      ],
      money: _moneyRows(data.budget),
      workers: [for (final c in data.contractors) _worker(c)],
      nextTime: note == null || note.isEmpty ? null : note,
    );
  }

  /// First day of the work: when it really started, else planned, else when
  /// the project was made.
  static DateTime? _start(Project p) =>
      p.actualStartDate ?? p.plannedStartDate ?? p.createdAt;

  static String _banner(double spent, double total) {
    if (total <= 0) return ProjectsCopy.doneNoBudget;
    final s = ProjectBudgetService.toCents(spent);
    final t = ProjectBudgetService.toCents(total);
    if (s < t) return ProjectsCopy.underBudget(ProjectMoney.whole(total - spent));
    if (s > t) return ProjectsCopy.overBudget(ProjectMoney.whole(spent - total));
    return ProjectsCopy.onBudget;
  }

  static DoneStat _moneyStat(double spent, double total) {
    if (total <= 0) {
      return DoneStat(ProjectMoney.whole(spent), 'SPENT', StatusTone.neutral);
    }
    final over = ProjectBudgetService.toCents(spent) > ProjectBudgetService.toCents(total);
    return DoneStat(
      ProjectMoney.whole(spent),
      'OF ${ProjectMoney.whole(total)}',
      over ? StatusTone.coral : StatusTone.lime,
    );
  }

  static DoneStat _timeStat(Project p, DateTime? start, DateTime end) {
    final took = start == null ? null : ProjectPlanService.daysBetween(start, end);
    final planned = p.plannedStartDate != null && p.plannedEndDate != null
        ? ProjectPlanService.daysBetween(p.plannedStartDate!, p.plannedEndDate!)
        : null;
    final value = took == null || took < 0 ? '—' : _span(took);
    if (planned == null || planned < 1 || took == null) {
      return DoneStat(value, 'TOTAL TIME', StatusTone.neutral);
    }
    return DoneStat(
      value,
      'PLANNED ${_span(planned, short: true)}',
      took > planned ? StatusTone.amber : StatusTone.lime,
    );
  }

  /// `5 wks` from 14 days up, else `9 days`.
  static String _span(int days, {bool short = false}) {
    if (days >= 14) {
      final weeks = (days / 7).round();
      return short ? '$weeks' : '$weeks wks';
    }
    return short ? '$days days' : (days == 1 ? '1 day' : '$days days');
  }

  static DoneStat _phaseStat(ProjectDoneData data) {
    final counted = ProjectStatusService.counted(data.phases).length;
    final done = ProjectStatusService.doneCount(data.phases);
    return DoneStat('$done of $counted', ProjectsCopy.plannedLabel, StatusTone.neutral);
  }

  static List<DoneMoneyRow> _moneyRows(ProjectBudgetSummary? budget) {
    if (budget == null) return const [];
    final lines = [
      for (final c in budget.categories)
        if (!c.isContingency && c.spent > 0) c,
    ]..sort((a, b) => b.spent.compareTo(a.spent));
    return [
      for (final c in lines.take(3))
        DoneMoneyRow(
          name: BudgetCategories.kitLabel(c.category),
          amountText: c.planned > 0
              ? '${ProjectMoney.whole(c.spent)} / ${ProjectMoney.whole(c.planned)}'
              : ProjectMoney.whole(c.spent),
          fraction: c.planned > 0 ? (c.spent / c.planned).clamp(0.0, 1.0) : null,
          tone: _tone(c),
        ),
    ];
  }

  static StatusTone _tone(CategoryBudgetLine c) {
    if (c.planned <= 0) return StatusTone.neutral;
    return switch (ProjectBudgetService.toneFor(spent: c.spent, planned: c.planned)) {
      BudgetTone.over => StatusTone.coral,
      BudgetTone.watch => StatusTone.amber,
      _ => StatusTone.cobalt,
    };
  }

  static DoneWorker _worker(ProjectContractor c) {
    final name = c.contactCompany ?? c.contactName;
    final role = c.role == null ? null : ContractorRoles.labelFor(c.role!);
    final paid = (c.amountPaid ?? 0) > 0 ? ProjectMoney.whole(c.amountPaid!) : null;
    return DoneWorker(
      initials: initialsOf(name),
      name: name,
      meta: [?role?.toUpperCase(), ?paid].join(' · '),
      rating: c.rating,
    );
  }

  /// "Ridgeline Electric" -> "RE".
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = [for (final w in words.take(2)) w[0].toUpperCase()];
    return letters.isEmpty ? '?' : letters.join();
  }
}
