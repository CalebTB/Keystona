import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_card_view.dart';
import '../projects_copy.dart';
import 'project_blueprint_tile.dart';
import 'project_budget_bar.dart';
import 'project_dashed_border.dart';
import 'project_phase_bar.dart';

/// A ghosted "Kitchen refresh" card that shows what a project looks like.
class ProjectsEmptyExample extends StatelessWidget {
  const ProjectsEmptyExample({super.key});

  static const _segments = [
    PhaseSegment(SegmentFill.done),
    PhaseSegment(SegmentFill.done),
    PhaseSegment(SegmentFill.current, fraction: 0.45),
    PhaseSegment(SegmentFill.future),
  ];

  /// $3,200 of $5,000.
  static const _spentFraction = 0.64;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Opacity(
        opacity: AuroraProjectSizes.exampleOpacity,
        child: ProjectDashedBorder(
          radius: AuroraRadius.xl,
          color: AuroraColors.inkCheckBorder,
          scale: a.of(1),
          child: ClipRRect(
            borderRadius: AuroraRadius.xl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: a.of(AuroraProjectSizes.exampleCover),
                  child: ProjectBlueprintTile(
                    cell: a.of(AuroraProjectSizes.coverGridCell),
                    radius: BorderRadius.zero,
                    borderColor: AuroraStructure.transparent,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: a.all(AuroraSpacing.space5),
                        child: const _ExampleTag(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    a.of(AuroraSpacing.space7),
                    a.of(AuroraSpacing.space6),
                    a.of(AuroraSpacing.space7),
                    a.of(AuroraSpacing.space7),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ProjectsCopy.exampleName,
                        style: AuroraType.h2.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(ProjectsCopy.exampleMeta, style: AuroraType.meta),
                      SizedBox(height: a.of(AuroraSpacing.space5)),
                      Text(
                        ProjectsCopy.examplePhase,
                        style: AuroraType.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space3)),
                      ProjectPhaseBar(
                        segments: _segments,
                        currentColor: AuroraColors.cobalt,
                        height: AuroraProjectSizes.barHeightLg,
                        gap: AuroraProjectSizes.barGapLg,
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space5)),
                      Text.rich(
                        TextSpan(
                          text: ProjectsCopy.exampleSpent,
                          style: AuroraType.number,
                          children: [
                            TextSpan(
                              text: ' ${ProjectsCopy.exampleOf}',
                              style: AuroraType.number.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space3)),
                      const ProjectBudgetBar(
                        fraction: _spentFraction,
                        color: AuroraColors.cobalt,
                        height: AuroraProjectSizes.barHeightLg,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExampleTag extends StatelessWidget {
  const _ExampleTag();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(ProjectsCopy.exampleTag, style: AuroraType.labelSm),
    );
  }
}
