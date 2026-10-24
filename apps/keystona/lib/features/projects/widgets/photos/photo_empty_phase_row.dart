import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';
import 'photo_dashed_box.dart';

/// Dashed row under a phase that has no photos yet.
class PhotoEmptyPhaseRow extends StatelessWidget {
  const PhotoEmptyPhaseRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: PhotosCopy.emptyPhase,
      child: PhotoDashedBox(
        radius: AuroraRadius.md,
        child: Container(
          constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.buttonHeightLg)),
          padding: a.symmetric(horizontal: AuroraSpacing.space6),
          child: Row(
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: a.of(AuroraIconSizes.lg),
                color: AuroraPhotosColors.dashedText,
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Expanded(
                child: Text(
                  PhotosCopy.emptyPhase,
                  style: AuroraType.buttonSm.copyWith(color: AuroraPhotosColors.dashedText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
