import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// White date pill on a photo (`OCT 3`).
class PhotoDatePill extends StatelessWidget {
  const PhotoDatePill({super.key, required this.label, this.small = false});

  final String label;

  /// The 8 pt variant used on picker tiles.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space2),
        vertical: a.of(AuroraPhotosSizes.pillPadV),
      ),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (small ? AuroraPhotosType.dateSmall : AuroraPhotosType.date)
            .copyWith(color: AuroraPhotosColors.datePillText),
      ),
    );
  }
}
