import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_insurance.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// Shimmer blocks that mirror the list: two stat tiles, the nudge, two cards.
class InsuranceListSkeleton extends StatelessWidget {
  const InsuranceListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraInsurance.cardGap));
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _Block(height: a.of(AuroraInsurance.skeletonTile))),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Expanded(child: _Block(height: a.of(AuroraInsurance.skeletonTile))),
          ],
        ),
        gap,
        _Block(height: a.of(AuroraInsurance.skeletonNudge)),
        gap,
        _Block(height: a.of(AuroraInsurance.skeletonCard)),
        gap,
        _Block(height: a.of(AuroraInsurance.skeletonCard)),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) =>
      LoadingSkeletonCard(height: height, borderRadius: AuroraRadius.xl);
}
