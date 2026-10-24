import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../projects_copy.dart';

/// "Mark project finished": a short confirmation. Resolves to true when the
/// person confirms.
class ProjectFinishSheet extends StatelessWidget {
  const ProjectFinishSheet({super.key, required this.allPhasesDone});

  /// True when the sheet opens because the last phase was just completed.
  final bool allPhasesDone;

  static Future<bool> show(
    BuildContext context, {
    required bool allPhasesDone,
  }) async {
    final result = await AuroraSheet.showAuto<bool>(
      context,
      title: ProjectsCopy.finishTitle,
      child: ProjectFinishSheet(allPhasesDone: allPhasesDone),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allPhasesDone) ...[
          Text(
            ProjectsCopy.finishAllDone,
            style: AuroraType.h3.copyWith(color: AuroraColors.olive),
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
        ],
        Text(
          ProjectsCopy.finishBody,
          style: AuroraSharedType.modalBody,
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        PrimaryButton(
          label: ProjectsCopy.finishConfirm,
          expand: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        GhostButton(
          label: ProjectsCopy.finishNotNow,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
