import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// Stands where the plan card and button go while the plan loads.
class PlanSkeleton extends StatelessWidget {
  const PlanSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      spacing: a.of(AuroraSpacing.space7),
      children: [
        LoadingSkeletonCard(height: a.of(AuroraSubSizes.skeletonCard)),
        LoadingSkeletonCard(height: a.minControl(AuroraSizes.buttonHeight)),
      ],
    );
  }
}
