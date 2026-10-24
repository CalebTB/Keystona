import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// A "More" row while its summary loads.
class ProjdocMoreSkeleton extends StatelessWidget {
  const ProjdocMoreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.all(AuroraSpacing.space6),
      child: Row(
        children: [
          LoadingSkeletonCard(
            height: a.of(AuroraPeopleSizes.docIcon),
            width: a.of(AuroraPeopleSizes.docIcon),
            borderRadius: AuroraRadius.md,
          ),
          SizedBox(width: a.of(AuroraSpacing.space6)),
          Expanded(
            child: LoadingSkeletonCard(
              height: a.of(AuroraPeopleSizes.skeletonLine),
              borderRadius: AuroraRadius.xs,
            ),
          ),
        ],
      ),
    );
  }
}
