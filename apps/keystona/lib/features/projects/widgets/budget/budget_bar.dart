import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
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
    this.trackKey,
    this.driven = false,
    this.colorDuration = AuroraMotionProjects.budgetGrow,
  });

  final double fraction;
  final BudgetTone tone;

  /// The taller bar under the overview total.
  final bool hero;

  /// Key on the track, so a flight can find where the fill ends (C2).
  final GlobalKey? trackKey;

  /// True when the caller animates [fraction] and [tone] itself (the overview
  /// hero, which turns the bar coral exactly when the count crosses the
  /// budget): the bar then draws them as given.
  final bool driven;

  /// How long a change of [tone] takes to cross over.
  final Duration colorDuration;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final height = a.of(
      hero ? AuroraBudgetSizes.barHeightHero : AuroraBudgetSizes.barHeight,
    );
    return ExcludeSemantics(
      child: Container(
        key: trackKey,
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
            // C2: a new expense grows the bar and may turn it over budget;
            // the first build draws the end state (no begin value to play).
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                end: fraction.clamp(0, AuroraBudgetSizes.barFull).toDouble(),
              ),
              duration: driven
                  ? Duration.zero
                  : AuroraMotion.of(
                      context,
                    ).jump(AuroraMotionProjects.budgetGrow),
              curve: AuroraMotion.out,
              builder: (_, width, _) => FractionallySizedBox(
                widthFactor: width,
                heightFactor: 1,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: BudgetPalette.fill(tone)),
                  duration: AuroraMotion.of(context).duration(colorDuration),
                  builder: (_, color, _) => ColoredBox(color: color!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
