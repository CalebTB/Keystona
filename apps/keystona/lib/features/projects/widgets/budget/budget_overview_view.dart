import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../budget_copy.dart';
import '../../models/project_budget_item.dart';
import 'budget_add_link.dart';
import 'budget_overview_row.dart';
import 'budget_chart.dart';
import 'budget_chart_legend.dart';
import 'budget_legend_item.dart';
import 'budget_hero.dart';
import 'budget_list_card.dart';
import 'budget_note_card.dart';
import 'budget_overview_model.dart';
import 'budget_tone_pill.dart';

/// The overview body: title block, total, plan note, chart, legend,
/// category list and the add link.
class BudgetOverviewView extends StatelessWidget {
  const BudgetOverviewView({
    super.key,
    required this.projectName,
    required this.onHold,
    required this.model,
    required this.onOpenCategory,
    required this.onAddExpense,
  });

  final String projectName;
  final bool onHold;
  final BudgetOverviewModel model;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final chip = model.chipLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          onHold
              ? BudgetCopy.onHoldEyebrow(projectName)
              : BudgetCopy.eyebrow(projectName),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.label,
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(BudgetCopy.budgetTitle, style: AuroraType.displayLg),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        BudgetHero(
          amount: model.amount,
          ofLabel: model.ofLabel,
          fraction: model.fraction,
          tone: model.tone,
          meta: model.meta,
          chip: chip == null
              ? null
              : BudgetTonePill(label: chip, tone: model.chipTone),
        ),
        gap,
        if (model.noteText != null) ...[
          BudgetNoteCard(
            text: model.noteText!,
            icon: model.noteAhead
                ? CupertinoIcons.arrow_up_right
                : CupertinoIcons.arrow_down_right,
          ),
          gap,
        ],
        BudgetChart(data: model.chart, semanticLabel: model.chartLabel),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        BudgetChartLegend(
          items: [
            const BudgetLegendItem(
              label: BudgetCopy.legendSpent,
              mark: BudgetLegendMark.solid,
              color: AuroraColors.ink,
            ),
            if (model.chart.plan.isNotEmpty)
              const BudgetLegendItem(
                label: BudgetCopy.legendPlan,
                mark: BudgetLegendMark.dashed,
                color: AuroraColors.cobalt,
              ),
            if (model.tripMode)
              const BudgetLegendItem(
                label: BudgetCopy.legendTrips,
                mark: BudgetLegendMark.dot,
                color: AuroraColors.coral,
              )
            else if (model.selectedCategory != null)
              BudgetLegendItem(
                label: BudgetCategories.kitLabel(model.selectedCategory!).toUpperCase(),
                mark: BudgetLegendMark.dot,
                color: AuroraColors.coral,
              ),
          ],
        ),
        gap,
        if (model.rows.isNotEmpty) ...[
          Semantics(
            label: BudgetCopy.categoriesLabel,
            child: BudgetListCard(
              children: [
                for (final line in model.rows)
                  BudgetOverviewRow(
                    line: line,
                    showCount: model.tripMode,
                    highlighted: line.category == model.selectedCategory,
                    onTap: () => onOpenCategory(line.category),
                  ),
              ],
            ),
          ),
          gap,
        ],
        BudgetAddLink(onTap: onAddExpense),
      ],
    );
  }
}
