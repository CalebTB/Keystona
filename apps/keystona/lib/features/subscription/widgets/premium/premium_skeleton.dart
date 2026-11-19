import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// Stands where the plan cards, timeline and button go while the offering
/// loads.
class PremiumSkeleton extends StatelessWidget {
  const PremiumSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final card = a.minControl(AuroraSubSizes.planCardMin);
    return Column(
      spacing: a.of(AuroraSpacing.space4),
      children: [
        LoadingSkeletonCard(height: card),
        LoadingSkeletonCard(height: card),
        LoadingSkeletonCard(height: a.of(AuroraSpacing.space10)),
      ],
    );
  }
}
