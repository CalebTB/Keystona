import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_tile.dart';

/// One day of the timeline: dot on a rail, the date and day number, the
/// journal note of that day, the phases, and the day's photos.
class PhotoTimelineRow extends StatelessWidget {
  const PhotoTimelineRow({
    super.key,
    required this.day,
    required this.last,
    required this.onPhotoTap,
  });

  final PhotoDay day;

  /// The oldest day has no rail below its dot.
  final bool last;
  final ValueChanged<ProjectPhoto> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final dot = a.of(AuroraPhotosSizes.timelineDot);
    final note = day.note;
    return Stack(
      children: [
        if (!last)
          Positioned(
            left: a.of(AuroraPhotosSizes.railInset),
            top: dot + a.of(AuroraSpacing.space1),
            bottom: 0,
            width: AuroraPhotosSizes.railWidth,
            child: const ColoredBox(color: AuroraPhotosColors.railLine),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: a.of(AuroraSpacing.space9)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: a.of(AuroraSpacing.space1) * AuroraPhotosSizes.half),
                child: Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: day.tone == PhotoPhaseTone.now
                        ? AuroraColors.cobalt
                        : AuroraColors.olive,
                  ),
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(day.dateLine, style: AuroraPhotosType.dayDate),
                    if (note != null) ...[
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.h3.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(day.meta, style: AuroraType.meta),
                    SizedBox(height: a.of(AuroraSpacing.space3)),
                    GridView.count(
                      crossAxisCount: AuroraPhotosSizes.timelineColumns,
                      mainAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
                      crossAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final p in day.photos)
                          PhotoTile(
                            key: ValueKey(p.id),
                            url: p.signedThumbUrl ?? p.signedUrl,
                            cacheKey: p.thumbnailPath ?? p.storagePath,
                            semanticLabel: PhotosCopy.photoLabel(null, PhotoFormat.date(p.date)),
                            onTap: () => onPhotoTap(p),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
