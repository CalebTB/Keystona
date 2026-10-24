import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// Cobalt outline "Add" pill with a camera.
class PhotosAddPill extends StatelessWidget {
  const PhotosAddPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: PhotosCopy.addTitle,
      enforceTouchTarget: true,
      child: Container(
        constraints: BoxConstraints(minHeight: a.of(AuroraSizes.buttonHeightSm)),
        padding: a.symmetric(horizontal: AuroraSpacing.pillHCompact),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(color: AuroraColors.cobalt, width: AuroraBorders.emphasis),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: a.of(AuroraIconSizes.sm),
              color: AuroraColors.cobalt,
            ),
            SizedBox(width: a.of(AuroraSpacing.space2)),
            Text(
              PhotosCopy.add,
              style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
            ),
          ],
        ),
      ),
    );
  }
}
