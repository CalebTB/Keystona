import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// The notes list while loading: the composer, then a few note cards.
class NoteSkeleton extends StatelessWidget {
  const NoteSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space6));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeletonCard(height: a.of(AuroraPeopleSizes.skeletonCard)),
        gap,
        for (var i = 0; i < AuroraPeopleSizes.skeletonRows; i++) ...[
          LoadingSkeletonCard(
            height: a.of(AuroraPeopleSizes.skeletonCard),
            borderRadius: AuroraRadius.xl,
          ),
          gap,
        ],
      ],
    );
  }
}
