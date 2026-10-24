import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_budget_summary.dart';
import 'budget_palette.dart';

/// Small outlined status pill ("FIXTURES $620 OVER", "NOT PAID", "PAID").
class BudgetTonePill extends StatelessWidget {
  const BudgetTonePill({super.key, required this.label, required this.tone});

  final String label;
  final BudgetTone tone;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: BudgetPalette.outline(tone),
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AuroraType.labelSm.copyWith(
          color: BudgetPalette.pillText(tone),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
