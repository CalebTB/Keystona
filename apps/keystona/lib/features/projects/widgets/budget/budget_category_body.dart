import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_trip.dart';
import 'budget_add_link.dart';
import 'budget_category_model.dart';
import 'budget_chart.dart';
import 'budget_cover_card.dart';
import 'budget_expense_list.dart';
import 'budget_hero.dart';
import 'budget_tone_pill.dart';
import 'receipt/budget_receipt_view.dart';

/// A category's page body. Plain list with a chart for small categories; the
/// itemized receipt for big ones.
class BudgetCategoryBody extends StatefulWidget {
  const BudgetCategoryBody({
    super.key,
    required this.model,
    required this.projectId,
    required this.projectName,
    required this.trips,
    required this.onEditLine,
    required this.onAddExpense,
    required this.onCover,
  });

  final BudgetCategoryModel model;
  final String projectId;
  final String projectName;
  final List<ProjectTrip> trips;
  final ValueChanged<ProjectBudgetItem> onEditLine;
  final VoidCallback onAddExpense;
  final VoidCallback onCover;

  @override
  State<BudgetCategoryBody> createState() => _BudgetCategoryBodyState();
}

class _BudgetCategoryBodyState extends State<BudgetCategoryBody> {
  /// The line that appeared last (a saved expense, Undo). The receipt view
  /// animates it in, also when this very add flipped the page to receipt mode.
  String? _enterId;

  @override
  void didUpdateWidget(BudgetCategoryBody old) {
    super.didUpdateWidget(old);
    final before = {for (final i in old.model.items) i.id};
    for (final i in widget.model.items) {
      if (!before.contains(i.id)) {
        _enterId = i.id;
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final projectId = widget.projectId;
    final projectName = widget.projectName;
    final trips = widget.trips;
    final onEditLine = widget.onEditLine;
    final onAddExpense = widget.onAddExpense;
    final onCover = widget.onCover;
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final cover = model.cover;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(index: 0, child: _Title(model: model)),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        if (model.receiptMode)
          AuroraRevealItem(
            index: 1,
            child: BudgetReceiptView(
              projectName: projectName,
              categoryLabel: model.label,
              items: model.items,
              trips: trips,
              budget: model.planned,
              onEditLine: onEditLine,
              enterId: _enterId,
            ),
          )
        else ...[
          AuroraRevealItem(
            index: 1,
            child: BudgetHero(
              amount: BudgetFormat.money(model.spent),
              ofLabel: model.planned > 0
                  ? BudgetCopy.of(BudgetFormat.money(model.planned))
                  : BudgetCopy.noBudgetSet,
              fraction: 0,
              tone: model.tone,
              meta: model.meta,
              showBar: false,
            ),
          ),
          gap,
          AuroraRevealItem(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BudgetChart(
                  data: model.chart,
                  compact: true,
                  semanticLabel:
                      '${model.label}: ${BudgetFormat.money(model.spent)} ${BudgetCopy.of(BudgetFormat.money(model.planned))}',
                ),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                Text(model.chartNote, style: AuroraType.meta),
              ],
            ),
          ),
          gap,
          AuroraRevealItem(
            index: 3,
            child: model.items.isNotEmpty
                ? BudgetExpenseList(
                    projectId: projectId,
                    items: model.items,
                    onOpen: onEditLine,
                  )
                : Text(
                    model.emptyText,
                    style: AuroraType.bodyLg.copyWith(
                      color: AuroraColors.inkBody,
                    ),
                  ),
          ),
        ],
        if (cover != null) ...[
          gap,
          AuroraRevealItem(
            index: 4,
            child: BudgetCoverCard(
              title: cover.title,
              body: cover.body,
              buttonLabel: cover.button,
              onCover: onCover,
            ),
          ),
        ],
        if (!model.receiptMode) ...[
          gap,
          AuroraRevealItem(index: 5, child: BudgetAddLink(onTap: onAddExpense)),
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
            Text(
              BudgetCopy.categoryEyebrow(model.label),
              style: AuroraType.label,
            ),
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
