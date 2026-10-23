import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_shared.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../hub_copy.dart';
import '../emergency_icons.dart';

/// READY (olive outline with a check) or NOT SET UP (amber outline). The word
/// always accompanies the color.
class HubStatusPill extends StatelessWidget {
  const HubStatusPill({super.key, required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = ready ? AuroraColors.olive : AuroraColors.amberDeep;
    final label = ready ? HubCopy.ready : HubCopy.notSetUp;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: ready ? AuroraColors.olive : AuroraColors.amber,
          width: AuroraBorders.regular,
        ),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space3,
          vertical: AuroraSpacing.space1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready) ...[
              Icon(
                EmergencyIcons.check,
                size: a.of(AuroraSharedSizes.pillCheck),
                color: color,
              ),
              SizedBox(width: a.of(AuroraSpacing.space1)),
            ],
            Text(label, style: AuroraHomeType.tag.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
