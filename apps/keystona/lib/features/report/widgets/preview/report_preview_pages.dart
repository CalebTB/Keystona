import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../report_share_copy.dart';
import 'report_page_paper.dart';

/// The pages on the grey desk, then the closing line.
class ReportPreviewPages extends StatelessWidget {
  const ReportPreviewPages({
    super.key,
    required this.images,
    required this.onRefresh,
  });

  final List<Uint8List> images;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        AuroraArchRefresh(onRefresh: onRefresh),
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: a.of(AuroraReportC.pageSideInset),
            vertical: a.of(AuroraReportC.pageGap),
          ),
          sliver: SliverList.separated(
            itemCount: images.length + 1,
            separatorBuilder: (_, _) =>
                SizedBox(height: a.of(AuroraReportC.pageGap)),
            itemBuilder: (_, i) {
              if (i == images.length) {
                return Text(
                  ReportShareCopy.previewEnd,
                  textAlign: TextAlign.center,
                  style: AuroraType.label.copyWith(
                    color: AuroraColors.inkSecondary,
                  ),
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AuroraReportC.pageMaxWidth,
                  ),
                  child: ReportPagePaper(
                    image: images[i],
                    label: ReportShareCopy.pageLabel(i + 1, images.length),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
