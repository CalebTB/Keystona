import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/breaker_entry.dart';

/// One breaker in the map: its number, what it runs and its amps. A match for
/// the chosen area fills cobalt; the others dim to 35%.
class BreakerCell extends StatelessWidget {
  const BreakerCell({
    super.key,
    required this.entry,
    this.highlighted = false,
    this.dimmed = false,
  });

  final BreakerEntry entry;
  final bool highlighted;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fg = highlighted ? AuroraColors.paper : AuroraColors.ink;
    final amps = entry.amps == null ? '' : '${entry.amps} A';
    return Semantics(
      container: true,
      label: [
        entry.number,
        entry.label,
        amps,
      ].where((s) => s.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: Opacity(
        opacity: dimmed ? AuroraOpacity.disabled : 1,
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraEmergencySizes.breakerMin),
          ),
          padding: a.symmetric(
            horizontal: AuroraSpacing.space3,
            vertical: AuroraSpacing.space2,
          ),
          decoration: BoxDecoration(
            color: highlighted ? AuroraColors.cobalt : AuroraColors.paper,
            borderRadius: AuroraEmergencyRadius.breaker,
            border: highlighted
                ? null
                : Border.all(
                    color: AuroraColors.inkTileBorder,
                    width: AuroraBorders.regular,
                  ),
          ),
          child: Row(
            children: [
              Container(
                width: a.of(AuroraEmergencySizes.breakerNumber),
                height: a.of(AuroraEmergencySizes.breakerNumber),
                decoration: BoxDecoration(
                  color: highlighted ? AuroraColors.paper : null,
                  borderRadius: AuroraEmergencyRadius.breakerNumber,
                  border: highlighted
                      ? null
                      : Border.all(
                          color: AuroraColors.inkCheckBorder,
                          width: AuroraBorders.regular,
                        ),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      entry.number,
                      style: AuroraEmergencyType.breakerNumberText.copyWith(
                        color: highlighted
                            ? AuroraColors.cobalt
                            : AuroraColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraEmergencyType.breakerName.copyWith(
                        color: fg,
                      ),
                    ),
                    if (amps.isNotEmpty)
                      Text(
                        amps,
                        style: AuroraEmergencyType.breakerAmps.copyWith(
                          color: highlighted
                              ? AuroraEmergencyColors.onCoralAlert
                              : AuroraColors.inkSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
