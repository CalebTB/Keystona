import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../report_share_copy.dart';

/// The PDF card: a small "PDF" tile, the file name and the real page count
/// and size.
class SharePdfPanel extends StatelessWidget {
  const SharePdfPanel({super.key, required this.fileName, required this.meta});

  final String fileName;

  /// `3 PAGES · 1.2 MB · A SNAPSHOT OF TODAY`; null while it is being built.
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space5,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(color: AuroraColors.inkBorder),
      ),
      child: Row(
        children: [
          Container(
            width: a.of(AuroraReportC.pdfBadgeWidth),
            height: a.of(AuroraReportC.pdfBadgeHeight),
            alignment: Alignment.bottomCenter,
            padding: EdgeInsets.only(bottom: a.of(AuroraSpacing.space2)),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.sm,
              border: Border.all(color: AuroraColors.inkBorderStrong),
            ),
            child: Text(
              ReportShareCopy.pdfBadge,
              style: AuroraType.labelSm.copyWith(color: AuroraColors.coralDeep),
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fileName, style: AuroraType.rowTitle),
                if (meta != null) Text(meta!, style: AuroraType.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
