import 'dart:typed_data';

import '../models/shutoff_photo.dart';

/// One photo slot in a sheet: the photo already saved, a newly picked one that
/// is uploaded on Save, or a removal that is applied on Save.
class ShutoffPhotoDraft {
  const ShutoffPhotoDraft({
    required this.photoType,
    this.existing,
    this.existingUrl,
    this.picked,
    this.removed = false,
  });

  /// A [ShutoffPhotoTypes] value.
  final String photoType;
  final ShutoffPhoto? existing;
  final String? existingUrl;
  final Uint8List? picked;
  final bool removed;

  bool get hasImage => picked != null || (existing != null && !removed);

  /// Something to apply on Save.
  bool get changed => picked != null || (removed && existing != null);

  ShutoffPhotoDraft withPicked(Uint8List bytes) => ShutoffPhotoDraft(
        photoType: photoType,
        existing: existing,
        existingUrl: existingUrl,
        picked: bytes,
      );

  ShutoffPhotoDraft withRemoved() => ShutoffPhotoDraft(
        photoType: photoType,
        existing: existing,
        existingUrl: existingUrl,
        removed: true,
      );

  /// The photo of [photoType] among [photos], with its signed URL.
  static ShutoffPhotoDraft of(
    String photoType,
    List<ShutoffPhoto> photos,
    Map<String, String> urls,
  ) {
    final found = photos.where((p) => p.photoType == photoType).firstOrNull;
    return ShutoffPhotoDraft(
      photoType: photoType,
      existing: found,
      existingUrl: found == null ? null : urls[found.id],
    );
  }
}
