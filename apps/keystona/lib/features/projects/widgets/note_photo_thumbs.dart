import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../models/project_photo.dart';

/// The photos attached to a note: small square thumbnails in a row that
/// wraps on narrow screens.
class NotePhotoThumbs extends StatelessWidget {
  const NotePhotoThumbs({super.key, required this.photos});

  final List<ProjectPhoto> photos;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraPeopleSizes.noteThumb);
    return Wrap(
      spacing: a.of(AuroraSpacing.space3),
      runSpacing: a.of(AuroraSpacing.space3),
      children: [
        for (final p in photos)
          ClipRRect(
            borderRadius: AuroraRadius.sm,
            child: Container(
              width: side,
              height: side,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AuroraColors.cobaltBorder,
                  width: AuroraBorders.regular,
                ),
                borderRadius: AuroraRadius.sm,
              ),
              child: _url(p) == null
                  ? const ColoredBox(color: AuroraColors.inkDisabledFill)
                  : CachedNetworkImage(
                      imageUrl: _url(p)!,
                      cacheKey: p.thumbnailPath ?? p.storagePath,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          const ColoredBox(color: AuroraColors.inkDisabledFill),
                      errorWidget: (_, _, _) =>
                          const ColoredBox(color: AuroraColors.inkDisabledFill),
                    ),
            ),
          ),
      ],
    );
  }

  static String? _url(ProjectPhoto p) => p.signedThumbUrl ?? p.signedUrl;
}
