import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../report_builder_copy.dart';
import 'report_record_ring.dart';

/// The outlined record card: ring, "Record is 86% complete", the counts and
/// the one receipt that would raise it most.
class ReportRecordCard extends StatelessWidget {
  const ReportRecordCard({
    super.key,
    required this.percent,
    required this.documented,
    required this.total,
    this.suggestion,
    this.onSuggestion,
  });

  final int percent;
  final int documented;
  final int total;

  /// The link line, already worded; null hides it.
  final String? suggestion;
  final VoidCallback? onSuggestion;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space6),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        spacing: a.of(AuroraSpacing.space6),
        children: [
          ReportRecordRing(
            percent: percent,
            size: AuroraReportBSizes.ring,
            stroke: AuroraReportBSizes.ringStroke,
            track: AuroraColors.inkBorder,
            progress: AuroraColors.olive,
            labelStyle: AuroraReportBType.ringLabel,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: a.of(AuroraSpacing.space1),
              children: [
                Text(
                  ReportBuilderCopy.recordTitle(percent),
                  style: AuroraReportBType.cardTitle,
                ),
                Text(
                  ReportBuilderCopy.recordBody(documented, total),
                  style: AuroraReportBType.hint,
                ),
                if (suggestion != null)
                  AuroraPressable(
                    onTap: onSuggestion,
                    child: Text(suggestion!, style: AuroraReportBType.link),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
