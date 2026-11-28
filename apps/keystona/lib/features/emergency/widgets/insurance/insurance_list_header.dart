import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../maintenance/widgets/reminders/reminders_back_link.dart';
import '../../insurance_copy.dart';

/// Back link, "+ Add" pill, eyebrow and the page title of InsuranceList.
class InsuranceListHeader extends StatelessWidget {
  const InsuranceListHeader({
    super.key,
    required this.eyebrow,
    required this.onBack,
    required this.onAdd,
  });

  final String eyebrow;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: RemindersBackLink(
                label: InsuranceCopy.back,
                onTap: onBack,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(child: _AddPill(onTap: onAdd)),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Text(
          eyebrow,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.label,
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(
            InsuranceCopy.title,
            style: AuroraInsuranceType.pageTitle,
          ),
        ),
      ],
    );
  }
}

class _AddPill extends StatelessWidget {
  const _AddPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      enforceTouchTarget: true,
      semanticLabel: InsuranceCopy.addTitle,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.of(AuroraSizes.buttonHeightSm),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.pillHCompact),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Text(
          InsuranceCopy.add,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
        ),
      ),
    );
  }
}
