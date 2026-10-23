import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../shutoff_copy.dart';
import '../emergency_icons.dart';

/// "Smell gas? Get out first." The gas screen's one coral surface, with a
/// white Call 911 button that never depends on data.
class GasAlertCard extends StatelessWidget {
  const GasAlertCard({super.key, required this.onCall911});

  final VoidCallback onCall911;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: a.all(AuroraSpacing.space7),
        decoration: const BoxDecoration(
          color: AuroraColors.coral,
          borderRadius: AuroraEmergencyRadius.alert,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  EmergencyIcons.warning,
                  size: a.of(AuroraIconSizes.lg),
                  color: AuroraColors.paper,
                ),
                SizedBox(width: a.of(AuroraSpacing.space4)),
                Expanded(
                  child: Text(
                    ShutoffCopy.gasAlertTitle,
                    style: AuroraEmergencyType.alertTitle,
                  ),
                ),
              ],
            ),
            SizedBox(height: a.of(AuroraSpacing.space4)),
            Text(
              ShutoffCopy.gasAlertBody,
              style: AuroraEmergencyType.alertBody,
            ),
            SizedBox(height: a.of(AuroraSpacing.space4)),
            AuroraPressable(
              onTap: onCall911,
              semanticLabel: ShutoffCopy.gasAlertButton,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: a.minControl(AuroraSizes.buttonHeight),
                ),
                padding: a.symmetric(horizontal: AuroraSpacing.pillH),
                decoration: const BoxDecoration(
                  color: AuroraColors.paper,
                  borderRadius: AuroraRadius.full,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      EmergencyIcons.phone,
                      size: a.of(AuroraIconSizes.sm),
                      color: AuroraEmergencyColors.onCoralButton,
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Flexible(
                      child: Text(
                        ShutoffCopy.gasAlertButton,
                        textAlign: TextAlign.center,
                        style: AuroraType.button.copyWith(
                          color: AuroraEmergencyColors.onCoralButton,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
