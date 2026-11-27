import 'package:flutter/cupertino.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import 'budget_expense_fields.dart';
import 'budget_expense_controllers.dart';
import 'budget_money_field.dart';

/// COMPARE TO AN ESTIMATE: collapsed until opened, then "You expected".
class BudgetExpenseEstimateSection extends StatelessWidget {
  const BudgetExpenseEstimateSection({
    super.key,
    required this.fields,
    required this.controllers,
    required this.open,
    required this.onToggle,
    required this.onChanged,
  });

  final BudgetExpenseFields fields;
  final BudgetExpenseControllers controllers;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onChanged;

  String? get _diffText {
    final est = fields.estimated;
    final raw = fields.rawAmount;
    if (est <= 0 || raw <= 0) return null;
    final diff = raw - est;
    if (diff > 0) return BudgetCopy.overBy(BudgetFormat.money2(diff));
    if (diff < 0) {
      final m = BudgetFormat.money2(-diff);
      return fields.isPaid ? BudgetCopy.saved(m) : BudgetCopy.underBy(m);
    }
    return BudgetCopy.rightOn;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final diff = _diffText;
    final over = fields.rawAmount > fields.estimated;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraPressable(
          onTap: onToggle,
          semanticLabel: BudgetCopy.compareToEstimate,
          selected: open,
          enforceTouchTarget: true,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  BudgetCopy.compareToEstimate.toUpperCase(),
                  style: AuroraType.sectionTitle,
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: AuroraMotion.of(context).jump(AuroraMotion.standard),
                curve: AuroraMotion.out,
                child: Icon(
                  CupertinoIcons.chevron_down,
                  size: a.of(AuroraIconSizes.sm),
                  color: AuroraColors.inkSubtle,
                ),
              ),
            ],
          ),
        ),
        if (open) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          BudgetMoneyField(
            label: BudgetCopy.youExpected,
            controller: controllers.estimate,
            onChanged: (v) {
              fields.estimate = v;
              onChanged();
            },
          ),
          if (diff != null) ...[
            SizedBox(height: a.of(AuroraSpacing.space4)),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: a.symmetric(
                  horizontal: AuroraSpacing.space4,
                  vertical: AuroraSpacing.space2,
                ),
                decoration: BoxDecoration(
                  color:
                      !over &&
                          fields.isPaid &&
                          fields.estimated != fields.rawAmount
                      ? AuroraColors.lime
                      : AuroraColors.paper,
                  borderRadius: AuroraRadius.full,
                  border: Border.all(
                    color: over
                        ? AuroraColors.coral
                        : AuroraColors.inkInputBorder,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: Text(
                  diff,
                  style: AuroraType.labelSm.copyWith(
                    color: over ? AuroraColors.coralDeep : AuroraColors.olive,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
