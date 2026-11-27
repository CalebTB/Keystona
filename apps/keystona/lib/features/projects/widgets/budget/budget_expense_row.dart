import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import 'budget_tone_pill.dart';

/// One purchase: name, "STORE · OCT 3 · RECEIPT", amount and a PAID /
/// NOT PAID pill. Tap opens the edit sheet.
class BudgetExpenseRow extends StatelessWidget {
  const BudgetExpenseRow({super.key, required this.item, required this.onTap});

  final ProjectBudgetItem item;
  final VoidCallback onTap;

  String get _meta {
    final parts = [
      if ((item.vendor ?? '').trim().isNotEmpty)
        item.vendor!.trim().toUpperCase(),
      BudgetFormat.dayUpper(item.date),
      if (item.receiptDocumentId != null) BudgetCopy.receiptWord,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel:
          '${item.name}, ${BudgetFormat.money(item.amount)}, ${item.isPaid ? BudgetCopy.paid : BudgetCopy.notPaid}',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraBudgetSizes.lineRowMinHeight),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.rowTitle,
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(_meta, maxLines: 2, style: AuroraType.meta),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: a.of(AuroraSpacing.space5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        BudgetFormat.money(item.amount),
                        style: AuroraType.rowTitle.copyWith(
                          color: item.isReturn ? AuroraColors.olive : null,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space2)),
                      BudgetTonePill(
                        label: item.isPaid
                            ? BudgetCopy.paid
                            : BudgetCopy.notPaid,
                        tone: item.isPaid ? BudgetTone.saved : BudgetTone.watch,
                      ),
                    ],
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
