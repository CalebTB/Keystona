import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// Placeholder shaped like the builder: header, record card, the purpose
/// cards and the section rows.
class ReportBuilderSkeleton extends StatelessWidget {
  const ReportBuilderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space8),
      children: [
        LoadingSkeletonCard(height: a.of(AuroraReportBSizes.skelHeader)),
        LoadingSkeletonCard(height: a.of(AuroraReportBSizes.skelCard)),
        LoadingSkeletonCard(height: a.of(AuroraReportBSizes.skelPicker)),
        LoadingSkeletonCard(height: a.of(AuroraReportBSizes.skelRows)),
      ],
    );
  }
}
