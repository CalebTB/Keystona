import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_empty_phase_row.dart';
import 'photo_more_tile.dart';
import 'photo_section_header.dart';
import 'photo_tag_pill.dart';
import 'photo_tile.dart';

/// One phase of the grid: header, 3-column tiles with a `+N MORE` tile, or
/// the dashed "add photos" row when the phase has none.
class PhotoGridSection extends StatelessWidget {
  const PhotoGridSection({
    super.key,
    required this.section,
    required this.expanded,
    required this.firstSection,
    required this.onPhotoTap,
    required this.onMore,
    required this.onAdd,
  });

  final PhotoSection section;
  final bool expanded;

  /// The first (newest) phase shows three rows before "+N MORE", the rest two.
  final bool firstSection;
  final ValueChanged<ProjectPhoto> onPhotoTap;
  final VoidCallback onMore;
  final VoidCallback onAdd;

  /// Cells shown before the more tile: three rows, then two.
  static const int _firstCells = 9;
  static const int _otherCells = 6;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final photos = section.photos;
    final cells = firstSection ? _firstCells : _otherCells;
    final overflow = !expanded && photos.length > cells;
    final shown = overflow ? cells - 1 : photos.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PhotoSectionHeader(
          title: section.title,
          tone: section.tone,
          note: section.range,
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (section.isEmpty)
          PhotoEmptyPhaseRow(onTap: onAdd)
        else
          GridView.count(
            crossAxisCount: AuroraPhotosSizes.gridColumns,
            mainAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
            crossAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final p in photos.take(shown))
                PhotoTile(
                  key: ValueKey(p.id),
                  url: p.signedThumbUrl ?? p.signedUrl,
                  cacheKey: p.thumbnailPath ?? p.storagePath,
                  semanticLabel: PhotosCopy.photoLabel(
                    PhotoTag.ofType(p.photoType)?.name,
                    PhotoFormat.date(p.date),
                  ),
                  dateLabel: PhotoFormat.date(p.date),
                  tag: PhotoTag.ofType(p.photoType),
                  onTap: () => onPhotoTap(p),
                ),
              if (overflow)
                PhotoMoreTile(count: photos.length - shown, onTap: onMore),
            ],
          ),
      ],
    );
  }
}
