import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import '../../providers/budget_data.dart';
import '../../services/project_budget_service.dart';
import 'budget_chart_data.dart';

/// What the overview shows, worked out from a [BudgetData]. Pure Dart: the
/// widgets only lay it out.
class BudgetOverviewModel {
  const BudgetOverviewModel({
    required this.amount,
    required this.spent,
    required this.total,
    required this.ofLabel,
    required this.fraction,
    required this.tone,
    required this.meta,
    required this.chipLabel,
    required this.chipTone,
    required this.noteText,
    required this.noteAhead,
    required this.chart,
    required this.tripMode,
    required this.selectedCategory,
    required this.rows,
    required this.chartLabel,
  });

  final String amount;

  /// The money behind [amount] and the budget behind [ofLabel].
  final double spent;
  final double total;
  final String ofLabel;
  final double fraction;
  final BudgetTone tone;
  final String meta;
  final String? chipLabel;
  final BudgetTone chipTone;

  /// "$2,740 ahead of the plan." or null when there is no plan to compare.
  final String? noteText;
  final bool noteAhead;
  final BudgetChartData chart;

  /// Big project: one dot per store trip and an item count per category.
  final bool tripMode;

  /// The category whose purchases are coral on the chart.
  final String? selectedCategory;
  final List<CategoryBudgetLine> rows;
  final String chartLabel;

  /// Smallest gap to the plan worth a note, in dollars.
  static const double _noteThreshold = 1;

  factory BudgetOverviewModel.from(BudgetData data, {required DateTime today}) {
    final s = data.summary;
    final project = data.project;
    final finished = project.status == 'completed';
    final tone = ProjectBudgetService.toneFor(
      spent: s.spent,
      planned: s.total,
      finished: finished,
    );
    final tripMode = _isBig(data);
    final tripCount = ProjectBudgetService.groupByTrip(
      data.items,
      data.trips,
    ).where((g) => g.trip != null || g.lines.length > 1).length;
    final left = s.left;
    final String meta;
    if (tripMode) {
      meta = left >= 0
          ? BudgetCopy.leftLines(
              BudgetFormat.money(left),
              s.itemCount,
              tripCount,
            )
          : BudgetCopy.overLines(
              BudgetFormat.money(-left),
              s.itemCount,
              tripCount,
            );
    } else {
      meta = left >= 0
          ? BudgetCopy.leftNotPaid(
              BudgetFormat.money(left),
              BudgetFormat.money(s.notPaid),
            )
          : BudgetCopy.overNotPaid(
              BudgetFormat.money(-left),
              BudgetFormat.money(s.notPaid),
            );
    }

    String? chip;
    var chipTone = BudgetTone.over;
    if (s.total > 0 || s.categories.isNotEmpty) {
      final over = s.overCategories;
      if (over.isNotEmpty) {
        chip = BudgetCopy.overChip(
          BudgetCategories.kitLabel(over.first.category),
          BudgetFormat.money(over.first.overBy),
        );
      } else if (s.isOver) {
        chip = BudgetCopy.overBudgetChip;
      } else if (s.itemCount > 0) {
        chip = BudgetCopy.everyCategoryOnBudget;
        chipTone = BudgetTone.saved;
      }
    }

    final plan = ProjectBudgetService.planCurve(data.phases);
    final ahead = ProjectBudgetService.aheadOfPlan(
      spent: s.spent,
      plan: plan,
      today: today,
    );
    String? note;
    var noteAhead = true;
    if (ahead != null && ahead.abs() >= _noteThreshold) {
      noteAhead = ahead > 0;
      note = noteAhead
          ? BudgetCopy.ahead(BudgetFormat.money(ahead))
          : BudgetCopy.behind(BudgetFormat.money(-ahead));
    }

    final selected = _selected(s);
    final chart = BudgetChartData.overview(
      items: data.items,
      phases: data.phases,
      total: s.total,
      today: today,
      selectedCategory: selected,
      tripDots: tripMode,
      capText: BudgetCopy.capLabel(BudgetFormat.money(s.total)),
      capWayUpText: BudgetCopy.capWayUp(BudgetFormat.money(s.total)),
    );
    return BudgetOverviewModel(
      amount: BudgetFormat.money(s.spent),
      spent: s.spent,
      total: s.total,
      ofLabel: s.total > 0
          ? BudgetCopy.of(BudgetFormat.money(s.total))
          : BudgetCopy.noBudgetSet,
      fraction: s.fraction,
      tone: tone,
      meta: meta,
      chipLabel: chip,
      chipTone: chipTone,
      noteText: note,
      noteAhead: noteAhead,
      chart: chart,
      tripMode: tripMode,
      selectedCategory: selected,
      rows: s.categories,
      chartLabel:
          '${BudgetFormat.money(s.spent)} spent ${BudgetCopy.of(BudgetFormat.money(s.total))}',
    );
  }

  /// A category with quantity lines or many lines makes the project "big".
  static bool _isBig(BudgetData data) {
    for (final c in data.summary.categories) {
      if (ProjectBudgetService.useReceiptMode(data.itemsIn(c.category))) {
        return true;
      }
    }
    return false;
  }

  static String? _selected(ProjectBudgetSummary s) {
    final over = s.overCategories;
    if (over.isNotEmpty) return over.first.category;
    CategoryBudgetLine? top;
    for (final c in s.categories) {
      if (c.isContingency || c.spent <= 0) continue;
      if (top == null || c.spent > top.spent) top = c;
    }
    return top?.category;
  }

  /// A line's own receipt-mode decision, for the category screen.
  static bool receiptModeFor(List<ProjectBudgetItem> items) =>
      ProjectBudgetService.useReceiptMode(items);
}
