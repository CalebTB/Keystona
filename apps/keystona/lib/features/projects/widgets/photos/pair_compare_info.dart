import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// Gap in days, the drag hint, and where the two photos come from.
class PairCompareInfo extends StatelessWidget {
  const PairCompareInfo({
    super.key,
    required this.gap,
    required this.hint,
    required this.meta,
  });

  final String gap;
  final String hint;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                gap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraPhotosType.gapLarge.copyWith(color: AuroraPhotosColors.onViewer),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Flexible(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraPhotosType.dayDate.copyWith(color: AuroraColors.lime),
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Text(
          meta,
          style: AuroraPhotosType.compareMeta.copyWith(color: AuroraPhotosColors.onViewerDim),
        ),
      ],
    );
  }
}
