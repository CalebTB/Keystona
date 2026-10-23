import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_hub.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// The Hub while loading: the header, the Call 911 card and the three
/// sections in their real places.
class EmergencyHubSkeleton extends StatelessWidget {
  const EmergencyHubSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final tight = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadingSkeletonCard(height: a.of(AuroraSizes.inputHeight)),
        gap,
        LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.callCardMin)),
        gap,
        for (var i = 0; i < AuroraEmergencySizes.skeletonShutoffs; i++) ...[
          LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.shutoffRowMin)),
          tight,
        ],
        gap,
        for (var i = 0; i < AuroraEmergencySizes.skeletonContacts; i++) ...[
          LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.contactRowMin)),
          tight,
        ],
        gap,
        LoadingSkeletonCard(height: a.of(AuroraEmergencySizes.contactRowMin)),
      ],
    );
  }
}
