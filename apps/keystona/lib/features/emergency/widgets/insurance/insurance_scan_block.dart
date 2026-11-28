import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../insurance_copy.dart';

/// "Scan the declarations page" with the PREMIUM tag. Coral outline; shown to
/// Premium users only.
class InsuranceScanBlock extends StatelessWidget {
  const InsuranceScanBlock({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: InsuranceCopy.scanTitle,
      child: Container(
        padding: a.all(AuroraInsurance.scanPad),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.coral,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.document_scanner_outlined,
              size: a.of(AuroraInsurance.scanGlyph),
              color: AuroraColors.coral,
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(InsuranceCopy.scanTitle, style: AuroraType.h3),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    InsuranceCopy.scanBody,
                    style: AuroraType.body.copyWith(
                      color: AuroraColors.inkBody,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            const _PremiumTag(),
          ],
        ),
      ),
    );
  }
}

class _PremiumTag extends StatelessWidget {
  const _PremiumTag();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraInsurance.tagPadH,
        vertical: AuroraInsurance.tagPadV,
      ),
      decoration: const BoxDecoration(
        color: AuroraColors.coral,
        borderRadius: AuroraRadius.full,
      ),
      child: Text(
        InsuranceCopy.scanTag,
        style: AuroraInsuranceType.pill.copyWith(color: AuroraColors.paper),
      ),
    );
  }
}
