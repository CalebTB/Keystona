import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../project_share_copy.dart';

/// "LINK ON" with "Turn off" at the right edge (invented; not drawn in the
/// kit). Shown while the project has an active link.
class ProjectShareLinkRow extends StatelessWidget {
  const ProjectShareLinkRow({super.key, required this.onTurnOff});

  final VoidCallback onTurnOff;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        Expanded(
          child: Text(ProjectShareCopy.linkActive, style: AuroraType.meta),
        ),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        AuroraPressable(
          onTap: onTurnOff,
          semanticLabel: ProjectShareCopy.turnOff,
          enforceTouchTarget: true,
          child: Text(
            ProjectShareCopy.turnOff,
            style: AuroraType.button.copyWith(color: AuroraColors.coralDeep),
          ),
        ),
      ],
    );
  }
}
