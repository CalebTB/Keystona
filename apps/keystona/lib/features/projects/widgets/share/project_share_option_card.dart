import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_d.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// One radio card: a circle, a title and a line under it. A card with no
/// [onTap] is drawn faded and cannot be picked.
class ProjectShareOptionCard extends StatelessWidget {
  const ProjectShareOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final enabled = onTap != null;
    final card = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.lg,
        border: Border.all(
          color: selected ? AuroraColors.ink : AuroraColors.inkBorderStrong,
          width: selected ? AuroraReportD.ringOn : AuroraReportD.ringOff,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space6),
          vertical: a.of(AuroraSpacing.space5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: a.of(AuroraReportD.radioTopInset)),
              child: _Radio(selected: selected),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AuroraType.h3),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    subtitle,
                    style: AuroraType.body.copyWith(
                      color: AuroraColors.inkBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      label: title,
      child: AuroraPressable(
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : AuroraReportD.disabledOpacity,
          child: card,
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(AuroraReportD.radio),
      height: a.of(AuroraReportD.radio),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AuroraColors.ink : AuroraColors.inkCheckBorder,
          width: selected
              ? AuroraReportD.radioBorderOn
              : AuroraReportD.radioBorderOff,
        ),
      ),
      child: selected
          ? Container(
              width: a.of(AuroraReportD.radioDot),
              height: a.of(AuroraReportD.radioDot),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.ink,
              ),
            )
          : null,
    );
  }
}
