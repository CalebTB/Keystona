import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../budget_copy.dart';

/// `Cancel | title | Save` row of a budget sheet. Save is grey until the
/// form is valid; [status] drives its saving arch and "Saved" (A4, A5).
class BudgetSheetHeader extends StatelessWidget {
  const BudgetSheetHeader({
    super.key,
    required this.title,
    required this.canSave,
    required this.status,
    required this.onCancel,
    required this.onSave,
  });

  final String title;
  final bool canSave;
  final SaveStatus status;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        AuroraPressable(
          onTap: onCancel,
          semanticLabel: BudgetCopy.cancel,
          enforceTouchTarget: true,
          child: Text(BudgetCopy.cancel, style: AuroraType.cancel),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AuroraType.sheetTitle.copyWith(color: AuroraColors.ink),
            ),
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        SaveButton(
          label: BudgetCopy.save,
          compact: true,
          status: status,
          onPressed: canSave ? onSave : null,
        ),
      ],
    );
  }
}
