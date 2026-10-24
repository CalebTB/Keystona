import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_summary.dart';
import 'budget_dashed_rule.dart';

/// Foot of the receipt: subtotal, returns, budget and what is LEFT.
class BudgetReceiptTotals extends StatelessWidget {
  const BudgetReceiptTotals({
    super.key,
    required this.totals,
    required this.left,
    required this.searching,
  });

  final ReceiptTotals totals;

  /// What is left of the category's budget (ignores any search).
  final double left;

  /// While searching, the subtotal reads MATCHING and returns are hidden.
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BudgetDashedRule(),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        _Row(
          label: searching ? BudgetCopy.matching : BudgetCopy.subtotal,
          value: BudgetFormat.money2(totals.subtotal),
        ),
        if (!searching && totals.returns != 0) ...[
          gap,
          _Row(
            label: BudgetCopy.returns,
            value: BudgetFormat.money2(totals.returns),
            color: AuroraColors.olive,
          ),
        ],
        gap,
        _Row(
          label: BudgetCopy.budget,
          value: BudgetFormat.money2(totals.budget),
        ),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        const BudgetDashedRule(),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(BudgetCopy.left, style: AuroraType.sectionTitle),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  BudgetFormat.money2(left),
                  style: AuroraBudgetType.receiptLeft.copyWith(
                    color: left < 0 ? AuroraColors.coralDeep : AuroraColors.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: AuroraType.meta.copyWith(color: color),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AuroraBudgetType.lineAmount.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
