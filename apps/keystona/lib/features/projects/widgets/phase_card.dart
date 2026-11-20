import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../models/project_phase.dart';
import '../phases_copy.dart';
import '../phases_rules.dart';
import 'phases/phase_card_details.dart';
import 'phases/phase_mark.dart';
import 'phases/phase_money_bar.dart';

/// One row of PhasesEditor: mark, number, name, dates and money bar; tapping
/// it opens the details (status, note, Edit details, Delete) inline.
class PhaseCard extends StatelessWidget {
  const PhaseCard({
    super.key,
    required this.phase,
    required this.numberLabel,
    required this.money,
    required this.open,
    required this.onToggle,
    required this.onStatus,
    required this.onEdit,
    required this.onDelete,
    this.conflictName,
    this.onConflictMarkDone,
    this.onConflictKeepBoth,
  });

  final ProjectPhase phase;

  /// "01"; null for a skipped phase (shows SKIP).
  final String? numberLabel;
  final PhaseMoney? money;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<String> onStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String? conflictName;
  final VoidCallback? onConflictMarkDone;
  final VoidCallback? onConflictKeepBoth;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final skipped = phase.status == 'cancelled';
    final dates = PhasesRules.datesLine(phase);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: open,
          label: '${phase.name}, $dates',
          excludeSemantics: true,
          onTap: onToggle,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: a.all(AuroraSpacing.space6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: a.of(AuroraBorders.regular)),
                    child: PhaseMark(status: phase.status),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space5)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              numberLabel ?? PhasesCopy.skipNumber,
                              style: AuroraType.meta.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AuroraColors.inkPlaceholder,
                              ),
                            ),
                            SizedBox(width: a.of(AuroraSpacing.space3)),
                            Expanded(
                              child: Text(
                                phase.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AuroraType.h3.copyWith(
                                  color: skipped
                                      ? AuroraColors.inkPlaceholder
                                      : AuroraColors.ink,
                                  decoration:
                                      skipped ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space1)),
                        Text(dates, style: AuroraType.meta),
                        if (money != null) ...[
                          SizedBox(height: a.of(AuroraSpacing.space3)),
                          PhaseMoneyBar(money: money!),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AuroraMotion.of(context).jump(AuroraMotion.standard),
                    curve: AuroraMotion.out,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: a.of(AuroraIconSizes.sm),
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AuroraMotion.of(context).jump(AuroraMotion.standard),
          curve: AuroraMotion.out,
          alignment: Alignment.topCenter,
          child: open
              ? PhaseCardDetails(
                  status: phase.status,
                  note: phase.description,
                  onStatus: onStatus,
                  onEdit: onEdit,
                  onDelete: onDelete,
                  conflictName: conflictName,
                  onConflictMarkDone: onConflictMarkDone,
                  onConflictKeepBoth: onConflictKeepBoth,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
