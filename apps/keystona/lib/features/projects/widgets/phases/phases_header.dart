import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../phases_copy.dart';

/// Eyebrow (project name, upper case) and the "Phases" title.
class PhasesHeader extends StatelessWidget {
  const PhasesHeader({super.key, required this.projectName, this.hint});

  /// Null while the project loads: the eyebrow is left out.
  final String? projectName;

  /// Optional line under the title.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (projectName != null) ...[
          Text(
            projectName!.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AuroraType.label,
          ),
          SizedBox(height: a.of(AuroraSpacing.space2)),
        ],
        Semantics(
          header: true,
          child: Text(PhasesCopy.title, style: AuroraPhaseType.title),
        ),
        if (hint != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(
            hint!,
            style: AuroraType.bodySm.copyWith(color: AuroraColors.inkBody),
          ),
        ],
      ],
    );
  }
}
