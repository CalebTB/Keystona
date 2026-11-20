import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../report/providers/report_builder_data.dart';
import '../../../report/report_builder_copy.dart';
import '../../../report/widgets/builder/report_record_ring.dart';

/// The ink "Home History Report" card at the end of the Home profile (kit
/// HomeProfile). The record ring and the next-receipt line appear once the
/// record has loaded; until then (or if it fails) the card is text only.
class HistoryReportCard extends ConsumerWidget {
  const HistoryReportCard({
    super.key,
    required this.propertyId,
    required this.onTap,
  });

  final String propertyId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final glance = ref.watch(reportRecordProvider(propertyId)).value;
    final next = glance?.suggestion?.title;
    final body = next == null
        ? ReportBuilderCopy.cardBody
        : '${ReportBuilderCopy.cardBody} ${ReportBuilderCopy.cardNext(next)}';
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: ReportBuilderCopy.cardTitle,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        padding: a.all(AuroraSpacing.space7),
        decoration: BoxDecoration(
          color: AuroraColors.ink,
          borderRadius: BorderRadius.circular(
            a.of(AuroraReportBSizes.profileCardRadius),
          ),
        ),
        child: Row(
          spacing: a.of(AuroraSpacing.space6),
          children: [
            if (glance != null)
              ReportRecordRing(
                percent: glance.recordPercent,
                size: AuroraReportBSizes.ringCard,
                stroke: AuroraReportBSizes.ringStroke,
                track: AuroraColors.onCoralTrack,
                progress: AuroraColors.lime,
                labelStyle: AuroraReportBType.ringLabelCard,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: a.of(AuroraSpacing.space1),
                children: [
                  Text(
                    ReportBuilderCopy.cardTitle,
                    style: AuroraType.h3.copyWith(color: AuroraColors.paper),
                  ),
                  Text(
                    body,
                    style: AuroraType.body.copyWith(
                      color: AuroraOnInk.secondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: a.of(AuroraIconSizes.sm),
              color: AuroraColors.paper,
            ),
          ],
        ),
      ),
    );
  }
}
