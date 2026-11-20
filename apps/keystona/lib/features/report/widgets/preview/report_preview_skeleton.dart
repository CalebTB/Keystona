import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// A page-shaped shimmer while the PDF is being made. Mirrors the real
/// layout: one paper page on the desk.
class ReportPreviewSkeleton extends StatelessWidget {
  const ReportPreviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraReportC.pageSideInset),
        vertical: a.of(AuroraReportC.pageGap),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AuroraReportC.pageMaxWidth,
          ),
          child: LayoutBuilder(
            builder: (_, box) => LoadingSkeletonCard(
              height: box.maxWidth / AuroraReportC.pageAspect,
            ),
          ),
        ),
      ),
    );
  }
}
