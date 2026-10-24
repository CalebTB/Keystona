import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import 'budget_receipt_model.dart';

/// One line of a trip: name, quantity words, amount. Tap to edit; returns
/// are olive.
class BudgetReceiptLine extends StatelessWidget {
  const BudgetReceiptLine({super.key, required this.item, required this.onTap});

  final ProjectBudgetItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = item.isReturn ? AuroraColors.olive : AuroraColors.ink;
    final qty = BudgetReceiptModel.lineQty(item);
    final name = item.isReturn ? BudgetCopy.returnName(item.name) : item.name;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$name, ${BudgetFormat.money2(item.amount)}',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space2)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraBudgetType.lineName.copyWith(color: color),
                    ),
                    if (qty != null)
                      Text(
                        qty,
                        style: AuroraType.meta.copyWith(
                          color: item.isReturn
                              ? AuroraColors.olive
                              : AuroraColors.inkSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: a.of(AuroraSpacing.space4)),
                  child: Text(
                    BudgetFormat.money2(item.amount),
                    textAlign: TextAlign.right,
                    style: AuroraBudgetType.lineAmount.copyWith(color: color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
