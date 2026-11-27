import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/project_phase.dart';
import '../../phases_copy.dart';
import '../../phases_rules.dart';

/// A phase row in reorder mode (MxReorder): numbered circle, name, timeline
/// and the 44 pt drag handle, with Edit details / Delete on a line of their
/// own. Hold the row (or drag the handle) to move it. Screen readers get
/// "Move up" / "Move down" actions instead of a drag.
class PhaseReorderRow extends StatelessWidget {
  const PhaseReorderRow({
    super.key,
    required this.phase,
    required this.index,
    required this.total,
    required this.onMove,
    required this.onEdit,
    required this.onDelete,
  });

  final ProjectPhase phase;

  /// 0-based position in the list (shown 1-based).
  final int index;
  final int total;

  /// Moves the phase by [delta] places (-1 up, +1 down).
  final ValueChanged<int> onMove;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final skipped = phase.status == 'cancelled';
    final badge = PhaseNumberBadge.sizeOf(context);
    final gap = a.of(AuroraSpacing.space5);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AuroraColors.paper,
          borderRadius: AuroraRadius.xl,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraPhaseSizes.rowMinHeight),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: a.of(AuroraSpacing.space6),
              right: a.of(AuroraSpacing.space2),
              top: a.of(AuroraSpacing.space3),
              bottom: a.of(AuroraSpacing.space3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: PhasesCopy.moveLabel(phase.name, index + 1, total),
                  customSemanticsActions: {
                    if (index > 0)
                      const CustomSemanticsAction(
                        label: PhasesCopy.moveUp,
                      ): () =>
                          onMove(-1),
                    if (index < total - 1)
                      const CustomSemanticsAction(
                        label: PhasesCopy.moveDown,
                      ): () =>
                          onMove(1),
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: ReorderableDelayedDragStartListener(
                          index: index,
                          child: Row(
                            children: [
                              PhaseNumberBadge(number: index + 1),
                              SizedBox(width: gap),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: a.of(AuroraSpacing.space2),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        phase.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AuroraType.h3.copyWith(
                                          color: skipped
                                              ? AuroraColors.inkPlaceholder
                                              : AuroraColors.ink,
                                          decoration: skipped
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      SizedBox(
                                        height: a.of(AuroraSpacing.space1),
                                      ),
                                      Text(
                                        PhasesRules.datesLine(phase),
                                        style: AuroraType.meta,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
                Padding(
                  padding: EdgeInsets.only(
                    left: badge + gap,
                    right: a.of(AuroraSpacing.space4),
                    top: a.of(AuroraSpacing.space2),
                  ),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: a.of(AuroraSpacing.space3),
                    runSpacing: a.of(AuroraSpacing.space2),
                    children: [
                      SecondaryButton(
                        label: PhasesCopy.editDetails,
                        onPressed: onEdit,
                      ),
                      AuroraPressable(
                        onTap: onDelete,
                        semanticLabel: PhasesCopy.delete,
                        enforceTouchTarget: true,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: a.of(AuroraSpacing.space5),
                          ),
                          child: Text(
                            PhasesCopy.delete,
                            style: AuroraType.buttonSm.copyWith(
                              color: AuroraColors.coralDeep,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The numbered ring on the left of a reorder row. It grows with the text
/// scale so a two digit number stays inside.
class PhaseNumberBadge extends StatelessWidget {
  const PhaseNumberBadge({super.key, required this.number});

  final int number;

  /// Edge length of the circle at the current screen and text scale.
  static double sizeOf(BuildContext context) => MediaQuery.textScalerOf(
    context,
  ).scale(context.aurora.of(AuroraPhaseSizes.number));

  @override
  Widget build(BuildContext context) {
    final size = sizeOf(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AuroraColors.inkCheckBorder,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Text(
          '$number',
          style: AuroraType.buttonSm.copyWith(color: AuroraColors.ink),
        ),
      ),
    );
  }
}
