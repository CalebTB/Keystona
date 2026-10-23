import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A shutoff photo filling its box: bytes just picked, or the stored photo.
/// The stored one is cached by [cacheKey] (its `filePath`), never by the
/// signed URL, which expires. Draws nothing when there is no picture, so a
/// blueprint-grid placeholder behind it shows through.
class ShutoffPhotoImage extends StatelessWidget {
  const ShutoffPhotoImage({super.key, this.picked, this.url, this.cacheKey});

  final Uint8List? picked;
  final String? url;
  final String? cacheKey;

  @override
  Widget build(BuildContext context) {
    final bytes = picked;
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover);
    }
    final source = url;
    if (source == null) return const SizedBox.shrink();
    // Offline, the cache hands back a file:// URL to the downloaded photo.
    if (source.startsWith('file://')) {
      return Image.file(
        File.fromUri(Uri.parse(source)),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }
    return CachedNetworkImage(
      imageUrl: source,
      cacheKey: cacheKey,
      fit: BoxFit.cover,
      fadeInDuration: Duration.zero,
      placeholder: (_, _) => const SizedBox.shrink(),
      errorWidget: (_, _, _) => const SizedBox.shrink(),
    );
  }
}
