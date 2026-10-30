import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// Shimmer skeleton of Home: header lines, the hero, quick actions, the
/// segmented control and three rows, in the order and proportions of the real
/// screen.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap));
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FractionallySizedBox(
            widthFactor: AuroraHomeTabSizes.skeletonTitleWidth,
            alignment: Alignment.centerLeft,
            child: LoadingSkeletonCard(
              height: a.of(AuroraHomeTabSizes.skeletonTitle),
              borderRadius: AuroraRadius.sm,
            ),
          ),
          gap,
          LoadingSkeletonCard(
            height: a.of(AuroraHomeTabSizes.skeletonHero),
            borderRadius: AuroraRadius.xxl,
          ),
          gap,
          LoadingSkeletonCard(
            height: a.of(AuroraHomeTabSizes.skeletonCard),
            borderRadius: AuroraRadius.banner,
          ),
          gap,
          LoadingSkeletonCard(
            height: a.of(AuroraHomeTabSizes.skeletonBar),
            borderRadius: AuroraRadius.full,
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          for (var i = 0; i < AuroraHomeTabSizes.skeletonRows; i++) ...[
            LoadingSkeletonCard(
              height: a.of(AuroraHomeTabSizes.skeletonRow),
              borderRadius: AuroraRadius.lg,
            ),
            SizedBox(height: a.of(AuroraHomeTabSizes.rowGap)),
          ],
        ],
      ),
    );
  }
}
