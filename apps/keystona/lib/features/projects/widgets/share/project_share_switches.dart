import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_d.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../project_share_copy.dart';
import '../project_section_label.dart';

/// One row of the SHOW group.
class ProjectShareSwitch {
  const ProjectShareSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
}

/// `SHOW` eyebrow over a bordered group of switch rows.
class ProjectShareSwitches extends StatelessWidget {
  const ProjectShareSwitches({super.key, required this.rows});

  final List<ProjectShareSwitch> rows;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectShareCopy.showEyebrow),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ClipRRect(
          borderRadius: AuroraRadius.xl,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.xl,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: AuroraBorders.hairline,
                      thickness: AuroraBorders.hairline,
                      color: AuroraColors.inkBorder,
                    ),
                  _SwitchRow(row: rows[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.row});

  final ProjectShareSwitch row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: a.of(AuroraReportD.switchRowMin)),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space6),
          vertical: a.of(AuroraSpacing.space4),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.title, style: AuroraType.h3),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(row.subtitle, style: AuroraType.meta),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            AuroraSwitch(
              value: row.value,
              onChanged: row.onChanged,
              semanticLabel: row.title,
            ),
          ],
        ),
      ),
    );
  }
}
