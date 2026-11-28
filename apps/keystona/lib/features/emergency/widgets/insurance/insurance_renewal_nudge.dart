import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../insurance_copy.dart';

/// The amber "Homeowners renews in 8 days" card with a chevron.
class InsuranceRenewalNudge extends StatelessWidget {
  const InsuranceRenewalNudge({
    super.key,
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.amber,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AuroraInsuranceType.nudgeTitle),
                  SizedBox(height: a.of(AuroraInsurance.tileInnerGap)),
                  Text(
                    InsuranceCopy.nudgeBody,
                    style: AuroraType.body.copyWith(
                      color: AuroraColors.inkBody,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Icon(
              CupertinoIcons.chevron_right,
              size: a.of(AuroraInsurance.chevron),
              color: AuroraColors.inkPlaceholder,
            ),
          ],
        ),
      ),
    );
  }
}
