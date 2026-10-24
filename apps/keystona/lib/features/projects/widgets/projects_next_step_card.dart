import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_section_label.dart';

/// The one coral surface of the Projects tab: the most urgent next step
/// across every project, with a call button, Snooze and a link to the rest.
class ProjectsNextStepCard extends StatelessWidget {
  const ProjectsNextStepCard({
    super.key,
    required this.projectName,
    required this.title,
    required this.onPrimary,
    required this.primaryLabel,
    required this.onSnooze,
    this.detail,
    this.moreCount = 0,
    this.onMore,
  });

  final String projectName;
  final String title;
  final String? detail;

  /// "Call Ridgeline Fence" or "Open project".
  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSnooze;
  final int moreCount;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectSectionLabel(
          '${ProjectsCopy.nextStepEyebrow} · ${projectName.toUpperCase()}',
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.banner,
            border: Border.all(
              color: AuroraColors.coral,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Padding(
            padding: a.all(AuroraSpacing.space7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: AuroraProjectType.title20),
                if (detail != null) ...[
                  SizedBox(height: a.of(AuroraSpacing.space2)),
                  Text(
                    detail!,
                    style: AuroraType.body.copyWith(
                      color: AuroraColors.inkSubtle,
                    ),
                  ),
                ],
                SizedBox(height: a.of(AuroraSpacing.space5)),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: primaryLabel,
                        onPressed: onPrimary,
                        expand: true,
                      ),
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    SecondaryButton(
                      label: ProjectsCopy.snooze,
                      onPressed: onSnooze,
                    ),
                  ],
                ),
                if (moreCount > 0 && onMore != null) ...[
                  SizedBox(height: a.of(AuroraSpacing.space5)),
                  const Divider(
                    height: AuroraBorders.hairline,
                    thickness: AuroraBorders.hairline,
                    color: AuroraColors.inkBorder,
                  ),
                  AuroraPressable(
                    onTap: onMore,
                    semanticLabel: ProjectsCopy.moreSteps(moreCount),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: a.minControl(AuroraProjectSizes.moreStepsMin),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ProjectsCopy.moreSteps(moreCount),
                              style: AuroraProjectType.quietLink,
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: a.of(AuroraProjectSizes.chevron),
                            color: AuroraColors.inkPlaceholder,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
