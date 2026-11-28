import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// Cobalt outline "+ Add" pill in the list's top bar.
class ContactAddPill extends StatelessWidget {
  const ContactAddPill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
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
          label,
          maxLines: 1,
          style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
        ),
      ),
    );
  }
}
