import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../emergency_icons.dart';

/// A cobalt-outline call card: a filled cobalt phone circle, "Call J&R
/// Plumbing" and a mono line under it. Tapping dials.
class ShutoffCallCard extends StatelessWidget {
  const ShutoffCallCard({
    super.key,
    required this.title,
    required this.meta,
    required this.onTap,
  });

  final String title;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraEmergencySizes.callRowMin),
        ),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: a.of(AuroraEmergencySizes.callRowCircle),
              height: a.of(AuroraEmergencySizes.callRowCircle),
              decoration: const BoxDecoration(
                color: AuroraColors.cobalt,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  EmergencyIcons.phone,
                  size: a.of(AuroraEmergencySizes.callRowGlyph),
                  color: AuroraColors.paper,
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AuroraEmergencyType.noticeTitle),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(meta, style: AuroraType.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
