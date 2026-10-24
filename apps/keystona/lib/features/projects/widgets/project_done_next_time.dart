import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_dashed_border.dart';
import 'project_section_label.dart';

/// "NEXT TIME": the person's note to their future self. Tap to write or edit.
class ProjectDoneNextTime extends StatelessWidget {
  const ProjectDoneNextTime({super.key, required this.onTap, this.note});

  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final text = note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.nextTimeEyebrow),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraPressable(
          onTap: onTap,
          semanticLabel: text ?? ProjectsCopy.nextTimeEmpty,
          child: text == null
              ? ProjectDashedBorder(
                  radius: AuroraRadius.xl,
                  color: AuroraProjectColors.dashed,
                  scale: a.of(1),
                  child: Padding(
                    padding: a.all(AuroraSpacing.space6),
                    child: Text(
                      ProjectsCopy.nextTimeEmpty,
                      style: AuroraProjectType.bodyMuted,
                    ),
                  ),
                )
              : Container(
                  padding: a.all(AuroraSpacing.space6),
                  decoration: BoxDecoration(
                    borderRadius: AuroraRadius.xl,
                    border: Border.all(
                      color: AuroraColors.inkBorder,
                      width: AuroraBorders.regular,
                    ),
                  ),
                  child: Text(text, style: AuroraProjectType.paragraph),
                ),
        ),
      ],
    );
  }
}
