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

/// One local shutoff: a small water tile, its name, where it is, and the mono
/// "OVAL HANDLE · TURN CLOCKWISE" line. Tapping opens it to edit.
class ShutoffLocalRow extends StatelessWidget {
  const ShutoffLocalRow({
    super.key,
    required this.label,
    required this.location,
    required this.summary,
    required this.onTap,
  });

  final String label;
  final String location;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraEmergencySizes.localRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: a.of(AuroraEmergencySizes.localTile),
                  height: a.of(AuroraEmergencySizes.localTile),
                  decoration: BoxDecoration(
                    borderRadius: AuroraRadius.tile,
                    border: Border.all(
                      color: AuroraColors.inkTileBorder,
                      width: AuroraBorders.regular,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      EmergencyIcons.forType('water'),
                      size: a.of(AuroraEmergencySizes.localTileGlyph),
                      color: AuroraColors.ink,
                    ),
                  ),
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AuroraType.rowTitle.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(location, style: AuroraEmergencyType.rowBody),
                    if (summary.isNotEmpty) ...[
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(summary, style: AuroraType.meta),
                    ],
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                EmergencyIcons.chevron,
                size: a.of(AuroraIconSizes.sm),
                color: AuroraColors.inkPlaceholder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
