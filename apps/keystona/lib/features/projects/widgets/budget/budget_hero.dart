import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_budget_summary.dart';
import 'budget_bar.dart';
import 'budget_palette.dart';

/// The big money line: "$8,420 of $14,500", its bar, then a meta line and
/// an optional status chip. [amountTone] colors the amount ("coral when
/// over").
class BudgetHero extends StatelessWidget {
  const BudgetHero({
    super.key,
    required this.amount,
    required this.ofLabel,
    required this.fraction,
    required this.tone,
    required this.meta,
    this.chip,
    this.showBar = true,
  });

  final String amount;
  final String ofLabel;
  final double fraction;
  final BudgetTone tone;
  final String meta;
  final Widget? chip;
  final bool showBar;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final amountColor = tone == BudgetTone.over
        ? BudgetPalette.text(tone)
        : AuroraBudgetType.heroAmount.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: a.of(AuroraSpacing.space3),
          children: [
            Text(
              amount,
              style: AuroraBudgetType.heroAmount.copyWith(color: amountColor),
            ),
            Text(ofLabel, style: AuroraBudgetType.heroOf),
          ],
        ),
        if (showBar) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          BudgetBar(fraction: fraction, tone: tone, hero: true),
        ],
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space5),
          runSpacing: a.of(AuroraSpacing.space3),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(meta, style: AuroraType.meta),
            ?chip,
          ],
        ),
      ],
    );
  }
}
