import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import 'phase_mark.dart';

/// One row of the ProjectDetail Phases list: mark, name, a mono line (dates and
/// money) and a short tag on the right (DONE / NOW / the start date).
class PhasesPanelRow extends StatelessWidget {
  const PhasesPanelRow({
    super.key,
    required this.status,
    required this.name,
    required this.meta,
    required this.tag,
  });

  final String status;
  final String name;
  final String meta;

  /// "DONE", "NOW", "OCT 26" or empty.
  final String tag;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final done = status == 'completed' || status == 'cancelled';
    final now = status == 'in_progress' || status == 'on_hold';
    return Semantics(
      container: true,
      label: '$name, $meta, $tag',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPhaseSizes.rowMinHeight),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: a.of(AuroraSpacing.space6),
            vertical: a.of(AuroraSpacing.space4),
          ),
          child: Row(
            children: [
              PhaseMark(status: status, panel: true),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.h3.copyWith(
                        color: done ? AuroraColors.inkSecondary : AuroraColors.ink,
                        decoration: status == 'cancelled'
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(meta, style: AuroraType.meta),
                  ],
                ),
              ),
              if (tag.isNotEmpty) ...[
                SizedBox(width: a.of(AuroraSpacing.space4)),
                Text(
                  tag,
                  style: AuroraType.rowDate.copyWith(
                    color: now ? AuroraColors.cobalt : AuroraColors.inkSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
