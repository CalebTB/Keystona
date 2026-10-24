import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// A loading placeholder for the documents screens: header lines, then a few
/// cards, in the shape of the real layout.
class ProjdocSkeleton extends StatelessWidget {
  const ProjdocSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space5));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: AuroraPeopleSizes.skeletonTitleFraction,
          child: LoadingSkeletonCard(
            height: a.of(AuroraPeopleSizes.skeletonTitle),
            borderRadius: AuroraRadius.sm,
          ),
        ),
        gap,
        for (var i = 0; i < AuroraPeopleSizes.skeletonRows; i++) ...[
          LoadingSkeletonCard(height: a.of(AuroraPeopleSizes.skeletonCard)),
          gap,
        ],
      ],
    );
  }
}
