import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// The contractor list while loading: one card of avatar + two lines + bar.
class ContractorSkeleton extends StatelessWidget {
  const ContractorSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < AuroraPeopleSizes.skeletonRows - 1; i++) ...[
          Row(
            children: [
              LoadingSkeletonCard(
                height: a.of(AuroraPeopleSizes.rowAvatar),
                width: a.of(AuroraPeopleSizes.rowAvatar),
                borderRadius: AuroraRadius.full,
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                      widthFactor: AuroraPeopleSizes.skeletonTitleFraction,
                      child: LoadingSkeletonCard(
                        height: a.of(AuroraPeopleSizes.skeletonLine),
                        borderRadius: AuroraRadius.xs,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space3)),
                    FractionallySizedBox(
                      widthFactor: AuroraPeopleSizes.skeletonMetaFraction,
                      child: LoadingSkeletonCard(
                        height: a.of(AuroraPeopleSizes.skeletonMeta),
                        borderRadius: AuroraRadius.xs,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space3)),
                    LoadingSkeletonCard(
                      height: a.of(AuroraPeopleSizes.barHeight),
                      borderRadius: AuroraRadius.full,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space9)),
        ],
        LoadingSkeletonCard(height: a.of(AuroraPeopleSizes.skeletonCard)),
      ],
    );
  }
}
