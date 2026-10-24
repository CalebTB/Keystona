import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';

/// A thin progress bar: [fraction] of the track filled with [color].
class ProjdocBar extends StatelessWidget {
  const ProjdocBar({
    super.key,
    required this.fraction,
    this.color = AuroraColors.cobalt,
  });

  /// 0..1.
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final height = context.aurora.of(AuroraPeopleSizes.barHeight);
    return ClipRRect(
      borderRadius: AuroraRadius.full,
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(color: AuroraColors.inkBorder),
            ),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraction.clamp(0.0, 1.0),
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
