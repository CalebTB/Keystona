import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/projects_list_view.dart';
import '../projects_copy.dart';
import 'project_group_card.dart';
import 'project_pill.dart';
import 'project_section_label.dart';

/// "LATER · 3": quiet rows for planned and paused projects.
class ProjectsLaterSection extends StatelessWidget {
  const ProjectsLaterSection({
    super.key,
    required this.rows,
    required this.onOpen,
  });

  final List<LaterRowView> rows;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectSectionLabel(ProjectsCopy.laterCount(rows.length)),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ProjectGroupCard(
          children: [for (final r in rows) _LaterRow(row: r, onOpen: onOpen)],
        ),
      ],
    );
  }
}

class _LaterRow extends StatelessWidget {
  const _LaterRow({required this.row, required this.onOpen});

  final LaterRowView row;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: () => onOpen(row.id),
      semanticLabel: '${row.name}, ${row.pill}',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraProjectSizes.laterRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space4,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraProjectType.cardTitle,
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(row.meta, style: AuroraType.meta),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              ProjectPill(row.pill),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                CupertinoIcons.chevron_right,
                size: a.of(AuroraProjectSizes.chevron),
                color: AuroraColors.inkPlaceholder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
