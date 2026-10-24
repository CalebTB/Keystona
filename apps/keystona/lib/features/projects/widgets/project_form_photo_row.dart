import 'dart:io';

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
import 'project_dashed_border.dart';

/// The cover tile and the dashed "before photo" tile at the top of the form.
class ProjectFormPhotoRow extends StatelessWidget {
  const ProjectFormPhotoRow({
    super.key,
    required this.onPickCover,
    required this.onPickBefore,
    this.cover,
    this.before,
  });

  final File? cover;
  final File? before;
  final VoidCallback onPickCover;
  final VoidCallback onPickBefore;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: AuroraProjectSizes.coverFlex,
            child: AuroraPressable(
              onTap: onPickCover,
              semanticLabel: ProjectsCopy.coverTag,
              child: AspectRatio(
                aspectRatio: AuroraProjectSizes.coverAspect,
                child: ProjectBlueprintTile(
                  cell: a.of(AuroraProjectSizes.coverGridCell),
                  radius: AuroraRadius.lg,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (cover != null) Image.file(cover!, fit: BoxFit.cover),
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: a.all(AuroraSpacing.space3),
                          child: const _Tag(ProjectsCopy.coverTag),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Expanded(
            flex: AuroraProjectSizes.beforeFlex,
            child: AuroraPressable(
              onTap: onPickBefore,
              semanticLabel: ProjectsCopy.beforeTag,
              child: ProjectDashedBorder(
                radius: AuroraRadius.lg,
                color: AuroraProjectColors.dashed,
                scale: a.of(1),
                child: ClipRRect(
                  borderRadius: AuroraRadius.lg,
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: a.of(AuroraProjectSizes.beforeTileMin),
                    ),
                    alignment: Alignment.center,
                    child: before != null
                        ? Image.file(
                            before!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.camera,
                                size: a.of(AuroraProjectSizes.cameraGlyph),
                                color: AuroraColors.inkSecondary,
                              ),
                              SizedBox(height: a.of(AuroraSpacing.space2)),
                              Text(
                                ProjectsCopy.beforeTag,
                                textAlign: TextAlign.center,
                                style: AuroraProjectType.pairPill.copyWith(
                                  color: AuroraColors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(text, style: AuroraType.labelSm),
    );
  }
}
