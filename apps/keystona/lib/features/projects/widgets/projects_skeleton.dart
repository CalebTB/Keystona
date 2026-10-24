import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';
import 'project_group_card.dart';

/// Skeleton for the Projects tab: header lines, the next-step card and three
/// project cards, mirroring the loaded layout.
class ProjectsSkeleton extends StatelessWidget {
  const ProjectsSkeleton({super.key});

  /// Cards drawn while loading.
  static const int cardCount = 3;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: AuroraProjectSizes.skeletonLineFraction,
          child: LoadingSkeletonCard(
            height: a.of(AuroraProjectSizes.skeletonLine),
            borderRadius: AuroraRadius.xs,
          ),
        ),
        gap,
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: AuroraProjectSizes.skeletonTitleFraction,
          child: LoadingSkeletonCard(
            height: a.of(AuroraProjectSizes.skeletonTitle),
            borderRadius: AuroraRadius.xs,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        LoadingSkeletonCard(
          height: a.of(AuroraProjectSizes.skeletonNextStep),
          borderRadius: AuroraRadius.banner,
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        ProjectGroupCard(
          children: [
            for (var i = 0; i < cardCount; i++)
              Padding(
                padding: a.all(AuroraSpacing.space6),
                child: LoadingSkeletonCard(
                  height: a.of(AuroraProjectSizes.skeletonCard),
                  borderRadius: AuroraRadius.md,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
