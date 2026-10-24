import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_trip.dart';
import 'budget_add_link.dart';
import 'budget_category_model.dart';
import 'budget_chart.dart';
import 'budget_cover_card.dart';
import 'budget_expense_row.dart';
import 'budget_hero.dart';
import 'budget_list_card.dart';
import 'budget_tone_pill.dart';
import 'receipt/budget_receipt_view.dart';

/// A category's page body. Plain list with a chart for small categories; the
/// itemized receipt for big ones.
class BudgetCategoryBody extends StatelessWidget {
  const BudgetCategoryBody({
    super.key,
    required this.model,
    required this.projectName,
    required this.trips,
    required this.onEditLine,
    required this.onAddExpense,
    required this.onCover,
  });

  final BudgetCategoryModel model;
  final String projectName;
  final List<ProjectTrip> trips;
  final ValueChanged<ProjectBudgetItem> onEditLine;
  final VoidCallback onAddExpense;
  final VoidCallback onCover;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final cover = model.cover;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(model: model),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        if (model.receiptMode)
          BudgetReceiptView(
            projectName: projectName,
            categoryLabel: model.label,
            items: model.items,
            trips: trips,
            budget: model.planned,
            onEditLine: onEditLine,
          )
        else ...[
          BudgetHero(
            amount: BudgetFormat.money(model.spent),
            ofLabel: model.planned > 0
                ? BudgetCopy.of(BudgetFormat.money(model.planned))
                : BudgetCopy.noBudgetSet,
            fraction: 0,
            tone: model.tone,
            meta: model.meta,
            showBar: false,
          ),
          gap,
          BudgetChart(
            data: model.chart,
            compact: true,
            semanticLabel:
                '${model.label}: ${BudgetFormat.money(model.spent)} ${BudgetCopy.of(BudgetFormat.money(model.planned))}',
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(model.chartNote, style: AuroraType.meta),
          gap,
          if (model.items.isNotEmpty)
            BudgetListCard(
              children: [
                for (final item in model.items)
                  BudgetExpenseRow(item: item, onTap: () => onEditLine(item)),
              ],
            )
          else
            Text(
              model.emptyText,
              style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkBody),
            ),
        ],
        if (cover != null) ...[
          gap,
          BudgetCoverCard(
            title: cover.title,
            body: cover.body,
            buttonLabel: cover.button,
            onCover: onCover,
          ),
        ],
        if (!model.receiptMode) ...[
          gap,
          BudgetAddLink(onTap: onAddExpense),
        ],
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.model});

  final BudgetCategoryModel model;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final chip = model.chipLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: a.of(AuroraSpacing.space4),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            Text(BudgetCopy.categoryEyebrow(model.label), style: AuroraType.label),
            if (chip != null && !model.receiptMode)
              BudgetTonePill(label: chip, tone: model.chipTone),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(model.label, style: AuroraType.displayLg),
        ),
      ],
    );
  }
}
