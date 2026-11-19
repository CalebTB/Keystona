import 'package:flutter/widgets.dart';

import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// Skeleton for the three blocks under the Export header.
class ExportSkeleton extends StatelessWidget {
  const ExportSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      spacing: a.of(AuroraSpacing.space8),
      children: [
        LoadingSkeletonCard(
          height: a.of(AuroraSettingsCSizes.skeletonCard),
          borderRadius: AuroraRadius.banner,
        ),
        LoadingSkeletonCard(height: a.of(AuroraSettingsCSizes.skeletonRows)),
        LoadingSkeletonCard(height: a.of(AuroraSettingsCSizes.skeletonYours)),
      ],
    );
  }
}
