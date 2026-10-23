import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_select_field.dart';
import '../../insurance_copy.dart';

/// Optional link to the policy PDF in Documents. The list's "Policy PDF"
/// button opens it.
class InsurancePdfField extends StatelessWidget {
  const InsurancePdfField({
    super.key,
    required this.name,
    required this.linked,
    required this.onPick,
    required this.onClear,
  });

  /// File name of the linked PDF (null when linked but not loaded this visit).
  final String? name;
  final bool linked;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraSelectField(
      label: InsuranceCopy.pdfLabel,
      value: linked ? (name ?? InsuranceCopy.policyPdf) : null,
      placeholder: InsuranceCopy.pdfPlaceholder,
      onTap: onPick,
      suffix: linked
          ? AuroraPressable(
              onTap: onClear,
              enforceTouchTarget: true,
              semanticLabel: InsuranceCopy.pdfClear,
              child: Icon(
                Icons.close,
                size: a.of(AuroraIconSizes.md),
                color: AuroraColors.inkSecondary,
              ),
            )
          : Icon(
              Icons.attach_file,
              size: a.of(AuroraIconSizes.md),
              color: AuroraColors.inkSecondary,
            ),
    );
  }
}
