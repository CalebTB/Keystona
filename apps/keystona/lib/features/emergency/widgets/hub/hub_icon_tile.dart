import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../home_profile/widgets/shared/dashed_border.dart';

/// The rounded icon tile on Hub rows: a hairline outline, or a dashed one when
/// the item is not set up yet.
class HubIconTile extends StatelessWidget {
  const HubIconTile({super.key, required this.icon, this.dashed = false});

  final IconData icon;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraEmergencySizes.tile);
    final glyph = Icon(
      icon,
      size: a.of(AuroraIconSizes.md),
      color: dashed ? AuroraColors.inkSecondary : AuroraColors.ink,
    );
    final tile = SizedBox.square(
      dimension: side,
      child: Center(child: glyph),
    );
    return ExcludeSemantics(
      child: dashed
          ? DashedBorder(borderRadius: AuroraRadius.md, child: tile)
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.md,
                border: Border.all(
                  color: AuroraColors.inkTileBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: tile,
            ),
    );
  }
}
