import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import 'phase_dashed_border.dart';

/// The round status mark of a phase: Done = olive disc with a lime check,
/// Active = cobalt ring with a dot, Skip = dashed ring, Planned = grey ring.
class PhaseMark extends StatelessWidget {
  const PhaseMark({super.key, required this.status, this.panel = false});

  /// `planning`, `in_progress`, `on_hold`, `completed` or `cancelled`.
  final String status;

  /// The 24 pt mark of the ProjectDetail panel instead of the 22 pt one.
  final bool panel;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(panel ? AuroraPhaseSizes.markPanel : AuroraPhaseSizes.mark);
    final done = status == 'completed';
    final active = status == 'in_progress' || status == 'on_hold';
    final skipped = status == 'cancelled';

    final Widget? inner = done
        ? Icon(
            Icons.check_rounded,
            size: a.of(AuroraPhaseSizes.markCheck),
            color: AuroraColors.lime,
          )
        : active
            ? Container(
                width: a.of(AuroraPhaseSizes.markDot),
                height: a.of(AuroraPhaseSizes.markDot),
                decoration: const BoxDecoration(
                  color: AuroraColors.cobalt,
                  shape: BoxShape.circle,
                ),
              )
            : null;

    final disc = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AuroraColors.olive : null,
        border: skipped
            ? null
            : Border.all(
                color: done
                    ? AuroraColors.olive
                    : active
                        ? AuroraColors.cobalt
                        : AuroraColors.inkCheckBorder,
                width: AuroraBorders.emphasis,
              ),
      ),
      child: inner,
    );
    return ExcludeSemantics(
      child: skipped
          ? PhaseDashedBorder(circle: true, color: AuroraColors.inkCheckBorder, child: disc)
          : disc,
    );
  }
}
