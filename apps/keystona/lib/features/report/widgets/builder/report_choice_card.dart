import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// A radio card (selected = ink fill, paper text): "Who it's for" and "Money".
/// [monoSub] renders the sub line as an uppercase mono caption (Money).
class ReportChoiceCard extends StatelessWidget {
  const ReportChoiceCard({
    super.key,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
    this.monoSub = false,
  });

  final String title;
  final String sub;
  final bool selected;
  final bool monoSub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final titleStyle = AuroraReportBType.cardTitle.copyWith(
      color: selected ? AuroraColors.paper : AuroraColors.ink,
    );
    final subColor = selected
        ? AuroraOnInk.secondary
        : AuroraColors.inkSecondary;
    final subStyle = monoSub
        ? AuroraType.helper.copyWith(color: subColor)
        : AuroraReportBType.cardSub.copyWith(color: subColor);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$title, $sub',
      excludeSemantics: true,
      child: AuroraPressable(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.minTouch),
          ),
          padding: a.symmetric(
            horizontal: AuroraSpacing.space5,
            vertical: AuroraSpacing.space5,
          ),
          decoration: BoxDecoration(
            color: selected ? AuroraColors.ink : AuroraColors.paper,
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: selected ? AuroraColors.ink : AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: a.of(AuroraSpacing.space1),
            children: [
              Text(title, style: titleStyle),
              Text(monoSub ? sub.toUpperCase() : sub, style: subStyle),
            ],
          ),
        ),
      ),
    );
  }
}
