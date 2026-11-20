import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../insurance_copy.dart';

/// The sheet header of the kit: Cancel left, centered title, Save pill right
/// (a grey pill until the form is valid).
class InsuranceFormHeader extends StatelessWidget {
  const InsuranceFormHeader({
    super.key,
    required this.title,
    required this.onCancel,
    required this.onSave,
    this.status = SaveStatus.idle,
  });

  final String title;
  final VoidCallback onCancel;

  /// Null disables Save.
  final VoidCallback? onSave;
  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          a.of(AuroraSpacing.screenPadH),
          a.of(AuroraSpacing.space2),
          a.of(AuroraSpacing.screenPadH),
          a.of(AuroraSpacing.space4),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AuroraPressable(
                    onTap: onCancel,
                    enforceTouchTarget: true,
                    child: Text(InsuranceCopy.cancel, style: AuroraType.cancel),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      constraints.maxWidth * AuroraSizes.sheetTitleFraction,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: a.of(AuroraSpacing.space3),
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.sheetTitle,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SaveButton(
                    label: InsuranceCopy.save,
                    onPressed: onSave,
                    status: status,
                    compact: true,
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
