import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// "Take the after now" card: cobalt outline, camera in a cobalt circle.
class PairTakeAfterCard extends StatelessWidget {
  const PairTakeAfterCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final circle = a.of(AuroraPhotosSizes.takeCircle);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: PhotosCopy.takeAfterNow,
      child: Container(
        constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.minTouch)),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(color: AuroraColors.cobalt, width: AuroraBorders.emphasis),
        ),
        child: Row(
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.cobalt,
              ),
              child: Icon(
                Icons.photo_camera_outlined,
                size: a.of(AuroraIconSizes.lg),
                color: AuroraColors.paper,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(PhotosCopy.takeAfterNow, style: AuroraType.h3),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(PhotosCopy.takeAfterHint, style: AuroraType.meta),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
