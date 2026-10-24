import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// The grid while loading: the view toggle and two phases of tiles.
class PhotosSkeleton extends StatelessWidget {
  const PhotosSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeletonCard(
          height: a.minControl(AuroraSizes.buttonHeightSm),
          borderRadius: AuroraRadius.md,
        ),
        for (var s = 0; s < AuroraPhotosSizes.skeletonSections; s++) ...[
          SizedBox(height: a.of(AuroraSpacing.space8)),
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: AuroraPhotosSizes.half,
              child: LoadingSkeletonCard(
                height: a.of(AuroraSpacing.space7),
                borderRadius: AuroraRadius.xs,
              ),
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          GridView.count(
            crossAxisCount: AuroraPhotosSizes.gridColumns,
            mainAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
            crossAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < AuroraPhotosSizes.skeletonTiles; i++)
                const LoadingSkeletonCard(
                  height: double.infinity,
                  borderRadius: AuroraRadius.sm,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
