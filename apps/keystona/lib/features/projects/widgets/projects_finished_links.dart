import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/project_money.dart';
import '../projects_copy.dart';

/// The two links to finished projects at the bottom of the Projects tab:
/// "6 projects completed this year  $9,250" and the "Finished · 4" card.
class ProjectsFinishedLinks extends StatelessWidget {
  const ProjectsFinishedLinks({
    super.key,
    required this.completedThisYear,
    required this.completedThisYearSpent,
    required this.finishedCount,
    required this.finishedNames,
    required this.onOpen,
  });

  final int completedThisYear;
  final double completedThisYearSpent;
  final int finishedCount;
  final List<String> finishedNames;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (completedThisYear > 0)
          AuroraPressable(
            onTap: onOpen,
            semanticLabel: ProjectsCopy.completedThisYear(completedThisYear),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: a.minControl(AuroraProjectSizes.completedRowMin),
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.checkmark_alt,
                    size: a.of(AuroraIconSizes.md),
                    color: AuroraColors.olive,
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space4)),
                  Expanded(
                    child: Text(
                      ProjectsCopy.completedThisYear(completedThisYear),
                      style: AuroraType.buttonSm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Text(
                    ProjectMoney.whole(completedThisYearSpent),
                    style: AuroraType.number.copyWith(
                      color: AuroraColors.inkSecondary,
                    ),
                  ),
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
        if (finishedCount > 0) ...[
          if (completedThisYear > 0) SizedBox(height: a.of(AuroraSpacing.space5)),
          AuroraPressable(
            onTap: onOpen,
            semanticLabel: ProjectsCopy.finishedRow(finishedCount),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraSpacing.space6),
                vertical: a.of(AuroraSpacing.space5),
              ),
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.xl,
                border: Border.all(
                  color: AuroraColors.inkBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: a.of(AuroraProjectSizes.finishedTile),
                    height: a.of(AuroraProjectSizes.finishedTile),
                    decoration: BoxDecoration(
                      color: AuroraColors.lime,
                      borderRadius: AuroraRadius.tile,
                      border: Border.all(
                        color: AuroraColors.olive,
                        width: AuroraBorders.emphasis,
                      ),
                    ),
                    child: Icon(
                      CupertinoIcons.checkmark_alt,
                      size: a.of(AuroraIconSizes.sm),
                      color: AuroraColors.olive,
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space5)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ProjectsCopy.finishedRow(finishedCount),
                          style: AuroraProjectType.cardTitle,
                        ),
                        if (finishedNames.isNotEmpty) ...[
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(
                            finishedNames.join(', ').toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AuroraType.meta,
                          ),
                        ],
                      ],
                    ),
                  ),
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
        ],
      ],
    );
  }
}
