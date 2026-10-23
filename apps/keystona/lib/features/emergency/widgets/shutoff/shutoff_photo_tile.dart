import 'package:flutter/material.dart';

import '../../../home_profile/widgets/shared/item_photo_tile.dart';
import '../../presenters/shutoff_photo_draft.dart';
import 'shutoff_photo_image.dart';

/// A shutoff photo on a detail page: the picture over a blueprint grid (the
/// grid alone when there is no photo) and a corner tag ("WIDE SHOT").
class ShutoffPhotoTile extends StatelessWidget {
  const ShutoffPhotoTile({
    super.key,
    required this.photo,
    required this.tag,
    required this.aspectRatio,
  });

  final ShutoffPhotoDraft photo;
  final String tag;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return ItemPhotoTile(
      tag: tag,
      aspectRatio: aspectRatio,
      image: ShutoffPhotoImage(
        url: photo.existingUrl,
        cacheKey: photo.existing?.filePath,
      ),
    );
  }
}
