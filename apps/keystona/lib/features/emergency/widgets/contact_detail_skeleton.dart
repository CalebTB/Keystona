import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// The contact page while loading: hero, action row and one card.
class ContactDetailSkeleton extends StatelessWidget {
  const ContactDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final hero = a.of(AuroraContactSizes.heroAvatar);
    return Column(
      children: [
        LoadingSkeletonCard(
          height: hero,
          width: hero,
          borderRadius: AuroraRadius.full,
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        FractionallySizedBox(
          widthFactor: AuroraContactSizes.skeletonTitleFraction,
          child: LoadingSkeletonCard(
            height: a.of(AuroraContactSizes.skeletonName),
          ),
        ),
        SizedBox(height: a.of(AuroraContactSizes.sectionGap)),
        LoadingSkeletonCard(height: a.of(AuroraContactSizes.actionHeight)),
        SizedBox(height: a.of(AuroraContactSizes.sectionGap)),
        LoadingSkeletonCard(height: a.of(AuroraContactSizes.skeletonCard)),
      ],
    );
  }
}
