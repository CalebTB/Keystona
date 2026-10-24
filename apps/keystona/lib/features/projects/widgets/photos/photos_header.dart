import 'package:flutter/widgets.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../photos_copy.dart';

/// Eyebrow (project name), "Photos" and the count line.
class PhotosHeader extends StatelessWidget {
  const PhotosHeader({super.key, required this.eyebrow, required this.summary});

  final String eyebrow;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Text(PhotosCopy.title, style: AuroraPhotosType.title),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Text(summary, style: AuroraType.meta),
      ],
    );
  }
}
