import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_blueprint_tile.dart';

/// The cover: the photo, or the blueprint grid with a "+ PHOTO" pill.
class ProjectDetailCover extends StatelessWidget {
  const ProjectDetailCover({
    super.key,
    required this.onAddPhoto,
    this.imageUrl,
    this.cacheKey,
  });

  final String? imageUrl;
  final String? cacheKey;
  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.of(AuroraProjectSizes.detailCoverMin),
      ),
      child: AspectRatio(
        aspectRatio: AuroraProjectSizes.detailCoverAspect,
        child: ProjectBlueprintTile(
          cell: a.of(AuroraProjectSizes.coverGridCell),
          radius: AuroraRadius.xl,
          imageUrl: imageUrl,
          cacheKey: cacheKey,
          borderColor: AuroraColors.inkBorder,
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: a.all(AuroraSpacing.space4),
              child: AuroraPressable(
                onTap: onAddPhoto,
                semanticLabel: 'Add a photo',
                enforceTouchTarget: true,
                child: Container(
                  padding: a.symmetric(
                    horizontal: AuroraSpacing.space3,
                    vertical: AuroraSpacing.space1,
                  ),
                  decoration: BoxDecoration(
                    color: AuroraColors.paper,
                    borderRadius: AuroraRadius.full,
                    border: Border.all(
                      color: AuroraColors.cobaltBorder,
                      width: AuroraBorders.regular,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.add,
                        size: a.of(AuroraIconSizes.xs),
                        color: AuroraColors.cobalt,
                      ),
                      SizedBox(width: a.of(AuroraSpacing.space1)),
                      Text(
                        ProjectsCopy.addPhoto,
                        style: AuroraType.labelSm.copyWith(
                          color: AuroraColors.cobalt,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
