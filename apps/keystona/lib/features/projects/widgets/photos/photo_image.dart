import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';

/// A project photo from its signed URL. The cache is keyed by the storage
/// path, not the URL, so a new signature does not refetch the file.
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.url,
    required this.cacheKey,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final String cacheKey;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const ground = ColoredBox(color: AuroraPhotosColors.placeholder);
    final link = url;
    if (link == null || link.isEmpty) return ground;
    return CachedNetworkImage(
      imageUrl: link,
      cacheKey: cacheKey,
      fit: fit,
      fadeInDuration: Duration.zero,
      placeholder: (_, _) => ground,
      errorWidget: (_, _, _) => ground,
    );
  }
}
