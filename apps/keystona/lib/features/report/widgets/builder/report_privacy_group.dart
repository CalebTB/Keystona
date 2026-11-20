import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../models/report_config.dart';
import '../../report_builder_copy.dart';
import 'builder_row_group.dart';

/// The four privacy switches.
class ReportPrivacyGroup extends StatelessWidget {
  const ReportPrivacyGroup({
    super.key,
    required this.privacy,
    required this.onChanged,
  });

  final ReportPrivacy privacy;
  final ValueChanged<ReportPrivacy> onChanged;

  @override
  Widget build(BuildContext context) {
    return BuilderRowGroup(
      children: [
        _Row(
          title: ReportBuilderCopy.hidePriceTitle,
          sub: ReportBuilderCopy.hidePriceSub,
          value: privacy.hidePrice,
          onChanged: (v) => onChanged(privacy.copyWith(hidePrice: v)),
        ),
        _Row(
          title: ReportBuilderCopy.ownerTitle,
          sub: ReportBuilderCopy.ownerSub,
          value: privacy.ownerLabel,
          onChanged: (v) => onChanged(privacy.copyWith(ownerLabel: v)),
        ),
        _Row(
          title: ReportBuilderCopy.maskTitle,
          sub: ReportBuilderCopy.maskSub,
          value: privacy.maskSerials,
          onChanged: (v) => onChanged(privacy.copyWith(maskSerials: v)),
        ),
        _Row(
          title: ReportBuilderCopy.interiorTitle,
          sub: ReportBuilderCopy.interiorSub,
          value: privacy.hideInteriorPhotos,
          onChanged: (v) => onChanged(privacy.copyWith(hideInteriorPhotos: v)),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.sub,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String sub;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space5,
      ),
      child: Row(
        spacing: a.of(AuroraSpacing.space5),
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: a.of(AuroraSpacing.space1),
              children: [
                Text(title, style: AuroraReportBType.rowTitle),
                Text(sub, style: AuroraType.meta),
              ],
            ),
          ),
          AuroraSwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: title,
          ),
        ],
      ),
    );
  }
}
