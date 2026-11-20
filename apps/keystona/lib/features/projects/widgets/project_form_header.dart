import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';

/// `Cancel | New project | Save`: the sheet header of the form. Save is a
/// grey pill until the form can be saved.
class ProjectFormHeader extends StatelessWidget {
  const ProjectFormHeader({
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
    return Container(
      padding: EdgeInsets.fromLTRB(
        a.of(AuroraSpacing.screenPadH),
        a.of(AuroraSpacing.space2),
        a.of(AuroraSpacing.screenPadH),
        a.of(AuroraSpacing.space4),
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AuroraPressable(
                  onTap: onCancel,
                  semanticLabel: ProjectsCopy.cancel,
                  enforceTouchTarget: true,
                  child: Text(ProjectsCopy.cancel, style: AuroraType.cancel),
                ),
              ),
            ),
            // Natural width, capped: the equal Expanded sides keep it centred.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: box.maxWidth * AuroraSizes.sheetTitleFraction,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: a.of(AuroraSpacing.space3),
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraType.sheetTitle,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SaveButton(
                  label: ProjectsCopy.save,
                  onPressed: onSave,
                  status: status,
                  compact: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
