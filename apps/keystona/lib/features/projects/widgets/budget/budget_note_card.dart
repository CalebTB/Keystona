import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// Amber-outline note under the total ("$2,740 ahead of the plan.").
class BudgetNoteCard extends StatelessWidget {
  const BudgetNoteCard({super.key, required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: double.infinity,
      padding: a.all(AuroraBudgetSizes.notePadding),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.amber,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: a.of(AuroraBudgetSizes.noteIcon),
            color: AuroraColors.amberDeep,
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Text(
              text,
              style: AuroraType.bodyLg.copyWith(
                fontWeight: FontWeight.w700,
                color: AuroraColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
