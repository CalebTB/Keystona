import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';
import 'phase_conflict_card.dart';
import 'phase_status_segments.dart';

/// The part of an opened phase row under its name: status control, the "still
/// active" question, the note, and Edit details / Delete.
class PhaseCardDetails extends StatelessWidget {
  const PhaseCardDetails({
    super.key,
    required this.status,
    required this.note,
    required this.onStatus,
    required this.onEdit,
    required this.onDelete,
    this.conflictName,
    this.onConflictMarkDone,
    this.onConflictKeepBoth,
  });

  final String status;

  /// The phase description; empty shows "No notes yet."
  final String? note;
  final ValueChanged<String> onStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Name of the other phase that is still active; null hides the question.
  final String? conflictName;
  final VoidCallback? onConflictMarkDone;
  final VoidCallback? onConflictKeepBoth;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final text = note == null || note!.trim().isEmpty ? PhasesCopy.noNotes : note!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        a.of(AuroraPhaseSizes.detailIndent),
        0,
        a.of(AuroraSpacing.space6),
        a.of(AuroraSpacing.space6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhaseStatusSegments(status: status, onPick: onStatus),
          if (conflictName != null) ...[
            SizedBox(height: a.of(AuroraSpacing.space5)),
            PhaseConflictCard(
              otherName: conflictName!,
              onMarkDone: onConflictMarkDone ?? () {},
              onKeepBoth: onConflictKeepBoth ?? () {},
            ),
          ],
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Text(text, style: AuroraType.body.copyWith(color: AuroraColors.inkBody)),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: PhasesCopy.editDetails,
                  onPressed: onEdit,
                  expand: true,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              AuroraPressable(
                onTap: onDelete,
                semanticLabel: PhasesCopy.delete,
                enforceTouchTarget: true,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space5)),
                  child: Text(
                    PhasesCopy.delete,
                    style: AuroraType.buttonSm.copyWith(color: AuroraColors.coralDeep),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
