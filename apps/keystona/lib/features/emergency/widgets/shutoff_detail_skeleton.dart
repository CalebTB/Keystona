import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_hub.dart';
import '../../../core/theme/aurora_home_b.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// A shutoff page while loading: heading, the WHERE text and photo, the steps
/// and a card, in their real places.
class ShutoffDetailSkeleton extends StatelessWidget {
  const ShutoffDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeletonCard(height: a.of(AuroraSizes.inputHeight)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.shutoffRowMin)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraHomeBSizes.skeletonHero)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraHomeBSizes.skeletonCard)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.callRowMin)),
      ],
    );
  }
}
