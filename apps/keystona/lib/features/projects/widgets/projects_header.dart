import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';

/// Eyebrow, "Projects" title, subtitle and the round + button.
class ProjectsHeader extends StatelessWidget {
  const ProjectsHeader({
    super.key,
    required this.eyebrow,
    this.subtitle,
    this.onAdd,
  });

  final String eyebrow;
  final String? subtitle;

  /// Null hides the + button (the empty showcase).
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: AuroraType.label),
              SizedBox(height: a.of(AuroraSpacing.space2)),
              Semantics(
                header: true,
                child: Text(ProjectsCopy.title, style: AuroraType.h1),
              ),
              if (subtitle != null) ...[
                SizedBox(height: a.of(AuroraSpacing.space2)),
                Text(subtitle!, style: AuroraProjectType.subtitle),
              ],
            ],
          ),
        ),
        if (onAdd != null) ...[
          SizedBox(width: a.of(AuroraSpacing.space5)),
          AuroraPressable(
            onTap: onAdd,
            semanticLabel: ProjectsCopy.newProjectLabel,
            child: Container(
              width: a.minControl(AuroraProjectSizes.addButton),
              height: a.minControl(AuroraProjectSizes.addButton),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AuroraColors.inkBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: Icon(
                CupertinoIcons.add,
                size: a.of(AuroraIconSizes.md),
                color: AuroraColors.ink,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
