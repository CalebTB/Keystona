import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../models/project_budget_summary.dart';
import 'budget_palette.dart';

/// A thin progress bar: [fraction] of the track filled in the tone's color.
/// Over 100% fills the track.
class BudgetBar extends StatelessWidget {
  const BudgetBar({
    super.key,
    required this.fraction,
    required this.tone,
    this.hero = false,
  });

  final double fraction;
  final BudgetTone tone;

  /// The taller bar under the overview total.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final height = a.of(
      hero ? AuroraBudgetSizes.barHeightHero : AuroraBudgetSizes.barHeight,
    );
    return ExcludeSemantics(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.hairline,
          ),
        ),
        child: ClipRRect(
          borderRadius: AuroraRadius.full,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0, AuroraBudgetSizes.barFull),
              heightFactor: 1,
              child: ColoredBox(color: BudgetPalette.fill(tone)),
            ),
          ),
        ),
      ),
    );
  }
}
