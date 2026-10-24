import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/project_card_view.dart';
import '../presenters/projects_list_view.dart';
import '../projects_copy.dart';
import 'project_group_card.dart';
import 'project_list_card.dart';
import 'project_section_label.dart';

/// "IN PROGRESS · 4" with the sort control and the project cards.
class ProjectsInProgressSection extends StatelessWidget {
  const ProjectsInProgressSection({
    super.key,
    required this.cards,
    required this.sort,
    required this.onSort,
    required this.onOpen,
  });

  final List<ProjectCardView> cards;
  final ProjectSort sort;
  final VoidCallback onSort;
  final ValueChanged<String> onOpen;

  static String sortLabel(ProjectSort sort) => switch (sort) {
        ProjectSort.needsLook => ProjectsCopy.sortNeedsLook,
        ProjectSort.soonestTarget => ProjectsCopy.sortTarget,
        ProjectSort.name => ProjectsCopy.sortName,
      };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectSectionLabel(
          ProjectsCopy.inProgressCount(cards.length),
          trailing: AuroraPressable(
            onTap: onSort,
            semanticLabel: '${ProjectsCopy.sortTitle}: ${sortLabel(sort)}',
            enforceTouchTarget: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    sortLabel(sort),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraProjectType.quietLink,
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space1)),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: a.of(AuroraIconSizes.xs),
                  color: AuroraColors.inkSubtle,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ProjectGroupCard(
          children: [
            for (final c in cards)
              ProjectListCard(view: c, onTap: () => onOpen(c.id)),
          ],
        ),
      ],
    );
  }
}
