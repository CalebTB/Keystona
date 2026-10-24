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

/// The `+2 MORE` tile that shows the rest of a phase's photos.
class PhotoMoreTile extends StatelessWidget {
  const PhotoMoreTile({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '${PhotosCopy.moreN(count)} ${PhotosCopy.more.toLowerCase()}',
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.sm,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          alignment: Alignment.center,
          padding: a.all(AuroraSpacing.space1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(PhotosCopy.moreN(count), style: AuroraPhotosType.moreCount),
                SizedBox(height: a.of(AuroraSpacing.space1) * AuroraPhotosSizes.half),
                Text(PhotosCopy.more, style: AuroraType.meta),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
