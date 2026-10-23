import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../hub_copy.dart';
import '../emergency_icons.dart';

/// The coral Call 911 card: the one coral surface on the Hub and the Empty
/// screen. It never depends on data.
class Call911Card extends StatelessWidget {
  const Call911Card({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: HubCopy.call911Title,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraEmergencySizes.callCardMin),
        ),
        padding: a.all(AuroraSpacing.space7),
        decoration: const BoxDecoration(
          color: AuroraColors.coral,
          borderRadius: AuroraRadius.banner,
        ),
        child: Row(
          children: [
            Container(
              width: a.of(AuroraEmergencySizes.callCircle),
              height: a.of(AuroraEmergencySizes.callCircle),
              decoration: const BoxDecoration(
                color: AuroraColors.paper,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  EmergencyIcons.phone,
                  size: a.of(AuroraEmergencySizes.callGlyph),
                  color: AuroraColors.coral,
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space6)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    HubCopy.call911Title,
                    style: AuroraEmergencyType.callTitle,
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    HubCopy.call911Body,
                    style: AuroraEmergencyType.callBody,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
