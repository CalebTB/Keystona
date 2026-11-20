import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';

/// Cancel | title | Save phase (the Save pill stays grey until the form is
/// valid), then a hairline.
class PhaseFormHeader extends StatelessWidget {
  const PhaseFormHeader({
    super.key,
    required this.title,
    required this.onCancel,
    required this.onSave,
    this.status = SaveStatus.idle,
  });

  final String title;
  final VoidCallback onCancel;

  /// Null keeps Save disabled.
  final VoidCallback? onSave;
  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space2),
            a.of(AuroraSpacing.screenPadH),
            a.of(AuroraSpacing.space4),
          ),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AuroraPressable(
                      onTap: onCancel,
                      semanticLabel: PhasesCopy.cancel,
                      enforceTouchTarget: true,
                      child: Text(PhasesCopy.cancel, style: AuroraType.cancel),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: box.maxWidth * AuroraSizes.sheetTitleFraction,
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
                      label: PhasesCopy.save,
                      compact: true,
                      status: status,
                      onPressed: onSave,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(
          height: AuroraBorders.hairline,
          thickness: AuroraBorders.hairline,
          color: AuroraColors.inkBorder,
        ),
      ],
    );
  }
}
