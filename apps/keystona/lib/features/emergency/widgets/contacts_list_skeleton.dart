import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';
import 'contact_group_card.dart';

/// The pinned/other list while loading: one card of rows in the real layout.
class ContactsListSkeleton extends StatelessWidget {
  const ContactsListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ContactGroupCard(
      children: [
        for (var i = 0; i < AuroraContactSizes.skeletonRows; i++)
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraContactSizes.rowMin),
            ),
            child: Padding(
              padding: a.symmetric(
                horizontal: AuroraSpacing.space6,
                vertical: AuroraSpacing.space4,
              ),
              child: Row(
                children: [
                  LoadingSkeletonCard(
                    height: a.of(AuroraContactSizes.avatar),
                    width: a.of(AuroraContactSizes.avatar),
                    borderRadius: AuroraRadius.full,
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space5)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: AuroraContactSizes.skeletonTitleFraction,
                          child: LoadingSkeletonCard(
                            height: a.of(AuroraContactSizes.skeletonLine),
                            borderRadius: AuroraRadius.xs,
                          ),
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space2)),
                        FractionallySizedBox(
                          widthFactor: AuroraContactSizes.skeletonMetaFraction,
                          child: LoadingSkeletonCard(
                            height: a.of(AuroraContactSizes.skeletonBar),
                            borderRadius: AuroraRadius.xs,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space5)),
                  LoadingSkeletonCard(
                    height: a.minControl(AuroraSizes.minTouch),
                    width: a.minControl(AuroraSizes.minTouch),
                    borderRadius: AuroraRadius.full,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
