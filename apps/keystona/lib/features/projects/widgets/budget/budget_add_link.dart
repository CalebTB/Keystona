import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../budget_copy.dart';
import 'budget_dashed_box.dart';

/// Dashed "+ Add an expense" row.
class BudgetAddLink extends StatelessWidget {
  const BudgetAddLink({super.key, required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final text = label ?? BudgetCopy.addAnExpense;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: text,
      child: BudgetDashedBox(
        padding: EdgeInsets.symmetric(
          vertical: a.of(AuroraSpacing.space7),
          horizontal: a.of(AuroraSpacing.space7),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.add,
                size: a.of(AuroraIconSizes.md),
                color: AuroraColors.ink,
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraType.button,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
