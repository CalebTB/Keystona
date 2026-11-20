import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_shell.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_d.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../project_blueprint_tile.dart';

/// Thumbnail, name and the `FINISHED MAY 24 · $2,240 · 31 PHOTOS` line.
class ProjectShareHeader extends StatelessWidget {
  const ProjectShareHeader({
    super.key,
    required this.name,
    required this.meta,
    this.thumbUrl,
  });

  final String name;
  final String meta;
  final String? thumbUrl;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraReportD.thumb);
    return Row(
      children: [
        SizedBox.square(
          dimension: size,
          child: ProjectBlueprintTile(
            cell: a.of(AuroraProjectSizes.thumbGridCell),
            radius: AuroraRadius.md,
            imageUrl: thumbUrl,
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.h2,
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              Text(meta, style: AuroraType.meta),
            ],
          ),
        ),
      ],
    );
  }
}
