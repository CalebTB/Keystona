import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';

/// A thin progress bar with an outlined track ([fraction] 0-1).
class ProjectBudgetBar extends StatelessWidget {
  const ProjectBudgetBar({
    super.key,
    required this.fraction,
    required this.color,
    required this.height,
  });

  final double fraction;
  final Color color;

  /// Token height; scaled here.
  final double height;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: SizedBox(
        height: a.of(height),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.bar,
            border: Border.all(
              color: AuroraColors.inkBorderStrong,
              width: AuroraBorders.regular,
            ),
          ),
          child: ClipRRect(
            borderRadius: AuroraRadius.bar,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
