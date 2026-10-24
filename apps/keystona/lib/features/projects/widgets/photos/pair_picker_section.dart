import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_section_header.dart';
import 'photo_tag_pill.dart';
import 'photo_tile.dart';

/// One phase of the picker: its photos in four columns. Photos that cannot
/// be the after are dimmed and counted as "N TOO EARLY".
class PairPickerSection extends StatelessWidget {
  const PairPickerSection({
    super.key,
    required this.section,
    required this.before,
    required this.after,
    required this.pickingAfter,
    required this.onPick,
  });

  final PhotoSection section;
  final ProjectPhoto? before;
  final ProjectPhoto? after;
  final bool pickingAfter;
  final ValueChanged<ProjectPhoto> onPick;

  bool _tooEarly(ProjectPhoto p) {
    final b = before;
    return pickingAfter &&
        b != null &&
        p.id != b.id &&
        !PhotoGroupingService.canBeAfter(b, p);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final early = section.photos.where(_tooEarly).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PhotoSectionHeader(
          title: section.title,
          tone: section.tone,
          note: early > 0
              ? PhotosCopy.tooEarly(early)
              : PhotosCopy.photosCount(section.photos.length),
          noteMuted: early > 0,
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        GridView.count(
          crossAxisCount: AuroraPhotosSizes.pickerColumns,
          mainAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
          crossAxisSpacing: a.of(AuroraPhotosSizes.tileGap),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final p in section.photos) _tile(p),
          ],
        ),
      ],
    );
  }

  Widget _tile(ProjectPhoto p) {
    final b = before;
    final isBefore = b != null && p.id == b.id;
    final off = _tooEarly(p);
    final date = PhotoFormat.date(p.date);
    return PhotoTile(
      key: ValueKey(p.id),
      url: p.signedThumbUrl ?? p.signedUrl,
      cacheKey: p.thumbnailPath ?? p.storagePath,
      semanticLabel: off ? '${PhotosCopy.notAvailable}: $date' : PhotosCopy.photoLabel(null, date),
      dateLabel: date,
      picker: true,
      tag: isBefore
          ? PhotoTag.before
          : (after != null && p.id == after!.id ? PhotoTag.after : null),
      selected: pickingAfter ? after?.id == p.id : isBefore,
      markedBefore: pickingAfter && isBefore,
      dimmed: off,
      sameSpot: pickingAfter &&
          b != null &&
          after?.id != p.id &&
          p.id != b.id &&
          PhotoGroupingService.sameSpot(b, p),
      onTap: off || (pickingAfter && isBefore) ? null : () => onPick(p),
    );
  }
}
