import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// Skeleton for the project detail: header lines, cover, summary and rows.
class ProjectDetailSkeleton extends StatelessWidget {
  const ProjectDetailSkeleton({super.key});

  /// Rows drawn under the summary while loading.
  static const int rowCount = 3;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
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
        SizedBox(height: a.of(AuroraSpacing.space3)),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: AuroraProjectSizes.skeletonTitleFraction,
          child: LoadingSkeletonCard(
            height: a.of(AuroraProjectSizes.skeletonTitle),
            borderRadius: AuroraRadius.xs,
          ),
        ),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraProjectSizes.skeletonCover)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraProjectSizes.skeletonSummary)),
        gap,
        for (var i = 0; i < rowCount; i++) ...[
          LoadingSkeletonCard(height: a.of(AuroraProjectSizes.skeletonRow)),
          SizedBox(height: a.of(AuroraSpacing.space3)),
        ],
      ],
    );
  }
}
