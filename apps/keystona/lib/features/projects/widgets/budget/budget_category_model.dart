import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import '../../providers/budget_data.dart';
import '../../services/project_budget_service.dart';
import 'budget_chart_data.dart';

/// An offer to cover an overage from the Contingency.
class CoverOffer {
  const CoverOffer({
    required this.amount,
    required this.title,
    required this.body,
    required this.button,
  });

  final double amount;
  final String title;
  final String body;
  final String button;
}

/// What a category's page shows, from a [BudgetData]. Pure Dart.
class BudgetCategoryModel {
  const BudgetCategoryModel({
    required this.category,
    required this.label,
    required this.items,
    required this.planned,
    required this.spent,
    required this.tone,
    required this.chipLabel,
    required this.chipTone,
    required this.meta,
    required this.chart,
    required this.chartNote,
    required this.receiptMode,
    required this.emptyText,
    required this.cover,
    required this.isContingency,
  });

  final String category;
  final String label;
  final List<ProjectBudgetItem> items;
  final double planned;
  final double spent;
  final BudgetTone tone;
  final String? chipLabel;
  final BudgetTone chipTone;
  final String meta;
  final BudgetChartData chart;
  final String chartNote;

  /// Itemized receipt instead of the plain list.
  final bool receiptMode;
  final String emptyText;
  final CoverOffer? cover;
  final bool isContingency;

  factory BudgetCategoryModel.from(
    BudgetData data,
    String category, {
    required DateTime today,
  }) {
    final line = data.line(category);
    final items = data.itemsIn(category);
    final planned = line?.planned ?? 0;
    final spent = line?.spent ?? 0;
    final isContingency = category == 'contingency';
    final tone = isContingency
        ? BudgetTone.none
        : ProjectBudgetService.toneFor(spent: spent, planned: planned);
    final label = BudgetCategories.kitLabel(category);

    String? chip;
    var chipTone = tone;
    if (isContingency) {
      chip = BudgetCopy.safetyNet;
    } else if (tone == BudgetTone.over) {
      chip = BudgetCopy.overPill(BudgetFormat.money(spent - planned));
    } else if (planned > 0) {
      chip = BudgetCopy.leftPill(BudgetFormat.money(planned - spent));
    }
    if (tone == BudgetTone.saved) chipTone = BudgetTone.onTrack;

    final notPaid = line?.notPaid ?? 0;
    final meta = items.isEmpty
        ? BudgetCopy.nothingSpentYet
        : notPaid > 0
        ? BudgetCopy.purchasesNotPaid(items.length, BudgetFormat.money(notPaid))
        : BudgetCopy.purchasesAllPaid(items.length);

    final over = tone == BudgetTone.over;
    String note;
    if (items.isEmpty) {
      note = BudgetCopy.nothingSpentYet;
    } else if (over) {
      final hit = ProjectBudgetService.wentOverOn(items, planned);
      note = hit == null
          ? BudgetCopy.hollowDot
          : BudgetCopy.wentOver(BudgetFormat.dayUpper(hit.date), hit.name);
    } else {
      note = BudgetCopy.hollowDot;
    }

    CoverOffer? cover;
    final contingency = data.line('contingency');
    if (over && !isContingency && contingency != null) {
      final available = contingency.planned - contingency.spent;
      final overBy = spent - planned;
      final amount = available < overBy ? available : overBy;
      if (amount > 0) {
        cover = CoverOffer(
          amount: ProjectBudgetService.round2(amount),
          title: BudgetCopy.categoryOver(label, BudgetFormat.money(overBy)),
          body: BudgetCopy.contingencyUntouched(BudgetFormat.money(available)),
          button: BudgetCopy.coverFromContingency(BudgetFormat.money(amount)),
        );
      }
    }

    return BudgetCategoryModel(
      category: category,
      label: label,
      items: items,
      planned: planned,
      spent: spent,
      tone: tone,
      chipLabel: chip,
      chipTone: chipTone,
      meta: meta,
      chart: BudgetChartData.category(
        items: items,
        planned: planned,
        today: today,
        over: over,
        capText: BudgetCopy.capLabel(BudgetFormat.money(planned)),
      ),
      chartNote: note,
      receiptMode: ProjectBudgetService.useReceiptMode(items),
      emptyText: isContingency
          ? BudgetCopy.noPurchasesSafetyNet
          : BudgetCopy.noPurchases,
      cover: cover,
      isContingency: isContingency,
    );
  }
}
