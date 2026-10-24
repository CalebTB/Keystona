import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_done_view.dart';
import '../projects_copy.dart';
import 'project_section_label.dart';

/// "WHO WORKED ON IT": one row per contractor with their rating.
class ProjectDoneWorkers extends StatelessWidget {
  const ProjectDoneWorkers({super.key, required this.workers});

  final List<DoneWorker> workers;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.workedEyebrow),
        for (final w in workers) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          _WorkerRow(worker: w),
        ],
      ],
    );
  }
}

class _WorkerRow extends StatelessWidget {
  const _WorkerRow({required this.worker});

  final DoneWorker worker;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final avatar = a.of(AuroraProjectSizes.avatar);
    return Container(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraProjectSizes.workerRowMin),
      ),
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space5,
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
            width: avatar,
            height: avatar,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: Text(worker.initials, style: AuroraProjectType.initials),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraProjectType.cardTitle,
                ),
                if (worker.meta.isNotEmpty) ...[
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(worker.meta, style: AuroraType.meta),
                ],
              ],
            ),
          ),
          if (worker.rating != null) ...[
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Semantics(
              label: 'Rated ${worker.rating} of ${AuroraProjectSizes.starCount}',
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < worker.rating!.clamp(0, AuroraProjectSizes.starCount); i++)
                      Icon(
                        CupertinoIcons.star_fill,
                        size: a.of(AuroraProjectSizes.star),
                        color: AuroraColors.amber,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
