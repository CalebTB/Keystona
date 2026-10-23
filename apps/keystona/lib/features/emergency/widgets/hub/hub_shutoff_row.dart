import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../hub_copy.dart';
import '../emergency_icons.dart';
import 'hub_icon_tile.dart';
import 'hub_status_pill.dart';

/// One shutoff on the Hub: icon tile, name, where it is, a mono summary, the
/// status pill and a chevron. A shutoff that is not set up has a dashed tile
/// and "Set it up · 2 min" instead of a summary.
class HubShutoffRow extends StatelessWidget {
  const HubShutoffRow({
    super.key,
    required this.utilityType,
    required this.ready,
    required this.onTap,
    this.location,
    this.summary,
  });

  final String utilityType;
  final bool ready;
  final String? location;
  final String? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final where = location == null || location!.trim().isEmpty
        ? HubCopy.locationHint(utilityType)
        : location!;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel:
          '${HubCopy.shutoffName(utilityType)}, '
          '${ready ? HubCopy.ready : HubCopy.notSetUp}',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraEmergencySizes.shutoffRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              HubIconTile(
                icon: EmergencyIcons.forType(utilityType),
                dashed: !ready,
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      HubCopy.shutoffName(utilityType),
                      style: AuroraType.rowTitle.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      where,
                      style: AuroraEmergencyType.rowBody.copyWith(
                        color: ready
                            ? AuroraColors.inkBody
                            : AuroraColors.inkSubtle,
                      ),
                    ),
                    if (ready && summary != null && summary!.isNotEmpty) ...[
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(summary!, style: AuroraType.meta),
                    ],
                    if (!ready) ...[
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(
                        HubCopy.setItUp,
                        style: AuroraEmergencyType.rowAction,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              HubStatusPill(ready: ready),
              if (ready) ...[
                SizedBox(width: a.of(AuroraSpacing.space2)),
                Icon(
                  EmergencyIcons.chevron,
                  size: a.of(AuroraIconSizes.sm),
                  color: AuroraColors.inkPlaceholder,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
