import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../projects_copy.dart';
import 'projects_empty_example.dart';
import 'projects_header.dart';
import 'projects_type_tiles.dart';

/// The empty Projects tab: a ghosted example, one cobalt button and a grid of
/// project types. Shown when the property has no projects at all.
class ProjectsEmptyView extends StatelessWidget {
  const ProjectsEmptyView({
    super.key,
    required this.onNew,
    required this.onPickType,
    this.showPlanNote = true,
  });

  final VoidCallback onNew;
  final ValueChanged<String> onPickType;

  /// "FREE PLAN INCLUDES 2 PROJECTS"; hidden for Premium.
  final bool showPlanNote;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectsHeader(eyebrow: ProjectsCopy.emptyEyebrow),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        const ProjectsEmptyExample(),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  ProjectsCopy.emptyTitle,
                  style: AuroraProjectType.title20,
                ),
              ),
              SizedBox(height: a.of(AuroraSpacing.space3)),
              Text(
                ProjectsCopy.emptyBody,
                style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkSubtle),
              ),
            ],
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        PrimaryButton(
          label: '+ ${ProjectsCopy.newProjectLabel}',
          onPressed: onNew,
          expand: true,
          large: true,
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        ProjectsTypeTiles(onPick: onPickType),
        if (showPlanNote) ...[
          SizedBox(height: a.of(AuroraSpacing.space8)),
          Text(
            ProjectsCopy.planNote,
            textAlign: TextAlign.center,
            style: AuroraType.meta,
          ),
        ],
      ],
    );
  }
}
