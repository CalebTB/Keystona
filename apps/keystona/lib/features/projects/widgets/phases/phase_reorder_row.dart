import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_phase.dart';
import '../../phases_copy.dart';
import '../../phases_rules.dart';
import 'phase_mark.dart';

/// A phase row in reorder mode: mark, name, dates and the 44 pt drag handle.
/// Screen readers get "Move up" / "Move down" actions instead of a drag.
class PhaseReorderRow extends StatelessWidget {
  const PhaseReorderRow({
    super.key,
    required this.phase,
    required this.index,
    required this.total,
    required this.onMove,
  });

  final ProjectPhase phase;

  /// 0-based position in the list.
  final int index;
  final int total;

  /// Moves the phase by [delta] places (-1 up, +1 down).
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final skipped = phase.status == 'cancelled';
    return Semantics(
      label: PhasesCopy.moveLabel(phase.name, index + 1, total),
      customSemanticsActions: {
        if (index > 0)
          const CustomSemanticsAction(label: PhasesCopy.moveUp): () => onMove(-1),
        if (index < total - 1)
          const CustomSemanticsAction(label: PhasesCopy.moveDown): () => onMove(1),
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPhaseSizes.rowMinHeight),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: a.of(AuroraSpacing.space6),
            right: a.of(AuroraSpacing.space2),
          ),
          child: Row(
            children: [
              PhaseMark(status: phase.status),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        phase.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.h3.copyWith(
                          color: skipped ? AuroraColors.inkPlaceholder : AuroraColors.ink,
                          decoration: skipped ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(PhasesRules.datesLine(phase), style: AuroraType.meta),
                    ],
                  ),
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: a.minControl(AuroraSizes.minTouch),
                    height: a.minControl(AuroraSizes.minTouch),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      size: a.of(AuroraPhaseSizes.gripIcon),
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
