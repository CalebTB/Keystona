import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../insurance_copy.dart';

/// "$2,638 A YEAR, ALL 3" and "8 days NEXT RENEWAL" side by side. The renewal
/// tile is amber and only drawn when a renewal is coming up.
class InsuranceStatTiles extends StatelessWidget {
  const InsuranceStatTiles({
    super.key,
    required this.yearlyValue,
    required this.yearlyCaption,
    this.renewalValue,
  });

  final String yearlyValue;
  final String yearlyCaption;

  /// "8 days"; null hides the tile.
  final String? renewalValue;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              value: yearlyValue,
              caption: yearlyCaption,
              valueColor: AuroraColors.ink,
              captionColor: AuroraColors.inkSecondary,
              borderColor: AuroraColors.inkBorder,
              borderWidth: AuroraBorders.regular,
            ),
          ),
          if (renewalValue != null) ...[
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Expanded(
              child: _Tile(
                value: renewalValue!,
                caption: InsuranceCopy.nextRenewalLabel,
                valueColor: AuroraColors.amberDeep,
                captionColor: AuroraColors.amberDeep,
                borderColor: AuroraColors.amber,
                borderWidth: AuroraBorders.emphasis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.value,
    required this.caption,
    required this.valueColor,
    required this.captionColor,
    required this.borderColor,
    required this.borderWidth,
  });

  final String value;
  final String caption;
  final Color valueColor;
  final Color captionColor;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraInsurance.tilePadV,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.lg,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AuroraInsuranceType.tileValue.copyWith(color: valueColor),
            ),
          ),
          SizedBox(height: a.of(AuroraInsurance.tileInnerGap)),
          Text(caption, style: AuroraType.helper.copyWith(color: captionColor)),
        ],
      ),
    );
  }
}
