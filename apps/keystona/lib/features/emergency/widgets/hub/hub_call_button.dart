import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../emergency_icons.dart';

/// The round cobalt-outline call button at the end of a row: a 44 pt target.
class HubCallButton extends StatelessWidget {
  const HubCallButton({super.key, required this.label, required this.onTap});

  /// Spoken label ("Call J&R Plumbing").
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
        width: a.minControl(AuroraSizes.minTouch),
        height: a.minControl(AuroraSizes.minTouch),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Center(
          child: Icon(
            EmergencyIcons.phone,
            size: a.of(AuroraIconSizes.sm),
            color: AuroraColors.cobalt,
          ),
        ),
      ),
    );
  }
}
