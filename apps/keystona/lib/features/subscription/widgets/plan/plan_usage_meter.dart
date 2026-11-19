import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../settings/models/plan_usage.dart';

/// One line of "What you're using": the name, the mono count and a bar.
/// Cobalt below 80 %, amber from 80 %, coral at the limit; the words
/// (`2 OF 2 · AT LIMIT`) always say it too.
class PlanUsageMeter extends StatelessWidget {
  const PlanUsageMeter({super.key, required this.name, required this.usage});

  final String name;
  final PlanUsage usage;

  static Color _fill(UsageTone tone) => switch (tone) {
    UsageTone.cobalt => AuroraColors.cobalt,
    UsageTone.amber => AuroraColors.amber,
    UsageTone.coral => AuroraColors.coral,
    UsageTone.none => AuroraStructure.transparent,
  };

  static Color _text(UsageTone tone) => switch (tone) {
    UsageTone.cobalt => AuroraColors.inkSubtle,
    UsageTone.amber => AuroraColors.amberDeep,
    UsageTone.coral => AuroraColors.coralDeep,
    UsageTone.none => AuroraColors.inkHelper,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tone = usage.tone;
    return Semantics(
      container: true,
      label: '$name, ${usage.label}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space2),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: a.of(AuroraSpacing.space3),
            children: [
              Text(name, style: AuroraType.rowTitle),
              Expanded(
                child: Text(
                  usage.label,
                  textAlign: TextAlign.end,
                  style: AuroraSubType.usageValue.copyWith(color: _text(tone)),
                ),
              ),
            ],
          ),
          Container(
            height: a.of(AuroraSubSizes.meterTrack),
            foregroundDecoration: BoxDecoration(
              borderRadius: AuroraRadius.bar,
              border: Border.all(
                color: AuroraColors.inkBorderStrong,
                width: AuroraBorders.regular,
              ),
            ),
            child: ClipRRect(
              borderRadius: AuroraRadius.bar,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: usage.fraction,
                  heightFactor: 1,
                  child: ColoredBox(color: _fill(tone)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
