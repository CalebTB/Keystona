import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import 'photo_image.dart';
import 'photo_viewer_action.dart';

/// Caption, meta, the strip of thumbnails and the three actions.
class PhotoViewerBottom extends StatelessWidget {
  const PhotoViewerBottom({
    super.key,
    required this.caption,
    required this.meta,
    required this.photos,
    required this.index,
    required this.isCover,
    required this.onPick,
    required this.onCover,
    required this.onCaption,
    required this.onDelete,
  });

  final String caption;
  final String meta;
  final List<ProjectPhoto> photos;
  final int index;
  final bool isCover;
  final ValueChanged<int> onPick;
  final VoidCallback onCover;
  final VoidCallback onCaption;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final thumb = a.of(AuroraPhotosSizes.viewerThumb);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AuroraPhotosColors.viewerClear, AuroraPhotosColors.viewerGradient],
          stops: [0, 0.3],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space7,
            vertical: AuroraSpacing.space7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AuroraPhotosType.viewerCaption
                    .copyWith(color: AuroraPhotosColors.onViewer),
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              Text(
                meta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AuroraPhotosType.viewerMeta
                    .copyWith(color: AuroraPhotosColors.onViewerDim),
              ),
              SizedBox(height: a.of(AuroraSpacing.space6)),
              SizedBox(
                height: thumb,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.zero,
                  itemCount: photos.length,
                  separatorBuilder: (_, _) => SizedBox(width: a.of(AuroraSpacing.space3)),
                  itemBuilder: (_, i) => _Thumb(
                    photo: photos[i],
                    size: thumb,
                    on: i == index,
                    onTap: () => onPick(i),
                  ),
                ),
              ),
              SizedBox(height: a.of(AuroraSpacing.space5)),
              const Divider(
                height: AuroraBorders.hairline,
                thickness: AuroraBorders.hairline,
                color: AuroraPhotosColors.viewerRule,
              ),
              Row(
                children: [
                  Expanded(
                    child: PhotoViewerAction(
                      icon: isCover ? Icons.check_circle_outline : Icons.photo_outlined,
                      label: isCover ? PhotosCopy.coverPhoto : PhotosCopy.setCover,
                      onTap: onCover,
                    ),
                  ),
                  Expanded(
                    child: PhotoViewerAction(
                      icon: Icons.edit_outlined,
                      label: PhotosCopy.editCaption,
                      onTap: onCaption,
                    ),
                  ),
                  Expanded(
                    child: PhotoViewerAction(
                      icon: Icons.delete_outline,
                      label: PhotosCopy.delete,
                      color: AuroraPhotosColors.viewerDelete,
                      onTap: onDelete,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.photo,
    required this.size,
    required this.on,
    required this.onTap,
  });

  final ProjectPhoto photo;
  final double size;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AuroraPressable(
      onTap: onTap,
      selected: on,
      semanticLabel: photo.caption ?? PhotosCopy.noCaption,
      child: Opacity(
        opacity: on ? 1 : AuroraPhotosOpacity.viewerThumb,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.tile,
            border: on
                ? Border.all(
                    color: AuroraPhotosColors.onViewer,
                    width: AuroraPhotosSizes.ringWidth,
                  )
                : null,
          ),
          child: ClipRRect(
            borderRadius: AuroraRadius.tile,
            child: SizedBox(
              width: size,
              height: size,
              child: PhotoImage(
                url: photo.signedThumbUrl ?? photo.signedUrl,
                cacheKey: photo.thumbnailPath ?? photo.storagePath,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
