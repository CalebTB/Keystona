import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';

/// "RENEWS OCT 13 · IN 8 DAYS": amber outline when [soon], grey otherwise.
/// The words always say it; colour only adds urgency.
class InsuranceRenewalPill extends StatelessWidget {
  const InsuranceRenewalPill({
    super.key,
    required this.label,
    required this.soon,
  });

  final String label;
  final bool soon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = soon ? AuroraColors.amberDeep : AuroraColors.inkSubtle;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraInsurance.pillPadH,
        vertical: AuroraInsurance.pillPadV,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: soon ? AuroraColors.amber : AuroraColors.inkBorderStrong,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label,
        style: AuroraInsuranceType.pill.copyWith(color: color),
      ),
    );
  }
}
