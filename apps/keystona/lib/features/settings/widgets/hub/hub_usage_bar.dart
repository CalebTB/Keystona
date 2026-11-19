import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_a.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/plan_usage.dart';

/// "DOCUMENTS ........ 12 OF 25" over a thin bar. The bar is cobalt, amber from
/// 80 % and coral at the limit; the words ("AT LIMIT") always say it too.
class HubUsageBar extends StatelessWidget {
  const HubUsageBar({super.key, required this.label, required this.usage});

  final String label;
  final PlanUsage usage;

  Color get _fill => switch (usage.tone) {
    UsageTone.coral => AuroraColors.coral,
    UsageTone.amber => AuroraColors.amber,
    _ => AuroraColors.cobalt,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: AuroraType.meta)),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(
              child: Text(
                usage.label,
                textAlign: TextAlign.end,
                style: AuroraType.meta,
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        ClipRRect(
          borderRadius: AuroraRadius.bar,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.bar,
              border: Border.all(
                color: AuroraColors.inkBorderStrong,
                width: AuroraBorders.regular,
              ),
            ),
            child: SizedBox(
              height: a.of(AuroraSettingsASizes.usageBar),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: usage.fraction,
                  heightFactor: 1,
                  child: ColoredBox(color: _fill),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
