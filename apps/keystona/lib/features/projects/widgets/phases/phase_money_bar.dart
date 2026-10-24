import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../phases_rules.dart';
import 'phase_tone_colors.dart';

/// Thin bar plus the money line ("$4,580 of $6,000") of a phase row.
class PhaseMoneyBar extends StatelessWidget {
  const PhaseMoneyBar({super.key, required this.money});

  final PhaseMoney money;

  /// Share of the row the bar takes before it reaches its maximum width.
  static const double _barShare = 0.45;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return LayoutBuilder(
      builder: (context, box) {
        final maxBar = a.of(AuroraPhaseSizes.moneyBarMaxWidth);
        final barWidth = (box.maxWidth * _barShare).clamp(0.0, maxBar);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: barWidth,
              child: PhaseBar(fraction: money.fraction, tone: money.tone),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Expanded(
              child: Text(
                money.line,
                style: AuroraType.bodySm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: money.tone.text,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The 6 pt bar: a 1 pt ring with a [tone] fill of [fraction] (0..1).
class PhaseBar extends StatelessWidget {
  const PhaseBar({super.key, required this.fraction, required this.tone});

  final double fraction;
  final PhaseTone tone;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Container(
        height: a.of(AuroraPhaseSizes.barHeight),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.bar,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.regular,
          ),
        ),
        child: ClipRRect(
          borderRadius: AuroraRadius.bar,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              heightFactor: 1,
              child: ColoredBox(color: tone.bar),
            ),
          ),
        ),
      ),
    );
  }
}
