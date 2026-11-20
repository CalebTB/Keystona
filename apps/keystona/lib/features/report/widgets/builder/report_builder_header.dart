import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../report_builder_copy.dart';

/// Eyebrow (address and the coral PREMIUM pill), the title and the lead line.
class ReportBuilderHeader extends StatelessWidget {
  const ReportBuilderHeader({super.key, this.address});

  /// The street line, shown uppercase; null hides the eyebrow text.
  final String? address;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space1),
          children: [
            if (address != null)
              Text(address!.toUpperCase(), style: AuroraType.label),
            Container(
              padding: a.symmetric(
                horizontal: AuroraReportBSizes.pillPadH,
                vertical: AuroraReportBSizes.pillPadV,
              ),
              decoration: const BoxDecoration(
                color: AuroraColors.coral,
                borderRadius: AuroraRadius.full,
              ),
              child: Text(
                ReportBuilderCopy.premiumPill,
                style: AuroraReportBType.pill,
              ),
            ),
          ],
        ),
        Text(ReportBuilderCopy.title, style: AuroraReportBType.title),
        Text(ReportBuilderCopy.lead, style: AuroraReportBType.lead),
      ],
    );
  }
}
