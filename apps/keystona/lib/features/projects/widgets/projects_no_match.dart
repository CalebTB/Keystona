import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../projects_copy.dart';

/// Shown under the search field when no project matches.
class ProjectsNoMatch extends StatelessWidget {
  const ProjectsNoMatch({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.all(AuroraSpacing.space9),
      child: Column(
        children: [
          Text(
            ProjectsCopy.noMatchTitle,
            textAlign: TextAlign.center,
            style: AuroraSharedType.stateTitle,
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(
            ProjectsCopy.noMatchBody,
            textAlign: TextAlign.center,
            style: AuroraSharedType.stateBody.copyWith(
              color: AuroraColors.inkSubtle,
            ),
          ),
        ],
      ),
    );
  }
}
