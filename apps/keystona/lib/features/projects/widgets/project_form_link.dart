import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_dashed_border.dart';

/// "LINK IT TO": the linked system or appliance as a navy chip, and a dashed
/// chip that opens the picker.
class ProjectFormLink extends StatelessWidget {
  const ProjectFormLink({super.key, required this.onPick, this.label});

  /// The linked item's name; null when nothing is linked.
  final String? label;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(ProjectsCopy.linkEyebrow, style: AuroraType.label),
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Wrap(
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            if (label != null)
              AuroraPressable(
                onTap: onPick,
                semanticLabel: label,
                enforceTouchTarget: true,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.of(AuroraProjectSizes.linkChip),
                  ),
                  alignment: Alignment.center,
                  padding: a.symmetric(horizontal: AuroraSpacing.space5),
                  decoration: const BoxDecoration(
                    color: AuroraColors.ink,
                    borderRadius: AuroraRadius.full,
                  ),
                  child: Text(
                    label!,
                    style: AuroraType.chip.copyWith(
                      color: AuroraColors.paper,
                    ),
                  ),
                ),
              )
            else
              AuroraPressable(
                onTap: onPick,
                semanticLabel: ProjectsCopy.linkAdd,
                enforceTouchTarget: true,
                child: ProjectDashedBorder(
                  radius: AuroraRadius.full,
                  color: AuroraColors.inkCheckBorder,
                  scale: a.of(1),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: a.of(AuroraProjectSizes.linkChip),
                    ),
                    padding: a.symmetric(horizontal: AuroraSpacing.space5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.add,
                          size: a.of(AuroraIconSizes.xs),
                          color: AuroraColors.inkBody,
                        ),
                        SizedBox(width: a.of(AuroraSpacing.space2)),
                        Flexible(
                          child: Text(
                            ProjectsCopy.linkAdd,
                            style: AuroraType.chip.copyWith(
                              color: AuroraColors.inkBody,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
