import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../budget_palette.dart';
import 'budget_after_bar.dart';
import 'budget_expense_fields.dart';

/// The live total of the expense and what it does to its category.
class BudgetExpenseTotalCard extends StatelessWidget {
  const BudgetExpenseTotalCard({
    super.key,
    required this.fields,
    required this.effect,
  });

  final BudgetExpenseFields fields;
  final ExpenseEffect effect;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final isReturn = fields.isReturn;
    final category = BudgetCategories.kitLabel(fields.category);
    final hasPlan = effect.planned > 0;
    return Container(
      width: double.infinity,
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isReturn ? BudgetCopy.moneyBack : BudgetCopy.total,
                      style: AuroraType.meta,
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(fields.math, maxLines: 2, style: AuroraType.meta),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    BudgetFormat.money2(fields.signedTotal),
                    style: AuroraBudgetType.formTotal.copyWith(
                      color: isReturn ? AuroraColors.olive : AuroraColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          const Divider(
            height: AuroraBorders.hairline,
            thickness: AuroraBorders.hairline,
            color: AuroraColors.inkBorder,
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(category, style: AuroraType.rowTitle)),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Flexible(
                child: Text(
                  hasPlan
                      ? '${BudgetFormat.money2(effect.before)} → ${BudgetFormat.money2(effect.after)}'
                      : BudgetFormat.money2(effect.after),
                  textAlign: TextAlign.right,
                  style: AuroraType.number.copyWith(
                    color: BudgetPalette.text(effect.tone),
                  ),
                ),
              ),
            ],
          ),
          if (hasPlan) ...[
            SizedBox(height: a.of(AuroraSpacing.space3)),
            BudgetAfterBar(
              before: effect.before,
              after: effect.after,
              planned: effect.planned,
              addColor: isReturn
                  ? AuroraColors.olive
                  : BudgetPalette.fill(effect.tone),
              hatched: isReturn,
            ),
          ],
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(effect.note, style: AuroraType.meta),
        ],
      ),
    );
  }
}
