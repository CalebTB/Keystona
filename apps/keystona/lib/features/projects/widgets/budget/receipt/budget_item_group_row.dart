import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../budget_format.dart';
import 'budget_receipt_model.dart';

/// One product across trips: name, total, quantity words (cobalt when the
/// product was bought more than once or returned) and a bar sized by money.
class BudgetItemGroupRow extends StatelessWidget {
  const BudgetItemGroupRow({super.key, required this.view});

  final ReceiptItemView view;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final g = view.group;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  g.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraBudgetType.lineName,
                ),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: a.of(AuroraSpacing.space4)),
                  child: Text(
                    BudgetFormat.money2(g.total),
                    textAlign: TextAlign.right,
                    style: AuroraBudgetType.lineAmount,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space1)),
          if (view.qtyText.isNotEmpty)
            Text(
              view.qtyText,
              style: AuroraType.meta.copyWith(
                color: view.merged
                    ? AuroraColors.cobalt
                    : AuroraColors.inkSecondary,
              ),
            ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          _Bar(fraction: view.barFraction),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: SizedBox(
        height: a.of(AuroraBudgetSizes.itemBarHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.full,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.hairline,
            ),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              heightFactor: 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AuroraColors.ink,
                  borderRadius: AuroraRadius.full,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
