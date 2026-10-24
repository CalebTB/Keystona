import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_form_values.dart';
import '../projects_copy.dart';
import 'project_section_label.dart';

/// "START WITH THESE PHASES": a numbered, read-only list with a guessed
/// amount per phase. Phases are edited on the project afterwards.
class ProjectFormPhases extends StatelessWidget {
  const ProjectFormPhases({
    super.key,
    required this.rows,
    required this.help,
  });

  final List<FormPhaseRow> rows;
  final String help;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(
          ProjectsCopy.phasesEyebrow,
          trailing: Text(
            ProjectsCopy.phasesNote,
            textAlign: TextAlign.right,
            style: AuroraProjectType.metaNote,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        for (final r in rows) ...[
          _Row(row: r),
          SizedBox(height: a.of(AuroraSpacing.space2)),
        ],
        Text(help, style: AuroraType.helper),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final FormPhaseRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final circle = a.of(AuroraProjectSizes.phaseNumber);
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space5,
        vertical: AuroraSpacing.space4,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: circle,
            height: circle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AuroraColors.inkCheckBorder,
                width: AuroraBorders.emphasis,
              ),
            ),
            child: Text('${row.number}', style: AuroraProjectType.phaseNumber),
          ),
          SizedBox(width: a.of(AuroraSpacing.space4)),
          Expanded(
            child: Text(row.name, style: AuroraProjectType.listTitle),
          ),
          if (row.amount.isNotEmpty) ...[
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Text(row.amount, style: AuroraType.meta),
          ],
        ],
      ),
    );
  }
}
