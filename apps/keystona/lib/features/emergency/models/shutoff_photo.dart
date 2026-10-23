import 'package:freezed_annotation/freezed_annotation.dart';

part 'shutoff_photo.freezed.dart';
part 'shutoff_photo.g.dart';

/// A photo of a main shutoff (`localId == null`) or of a local shutoff.
///
/// [filePath] is the key in the private `emergency-photos` bucket. Signed URLs
/// expire, so callers key cached files by [filePath], never by URL.
@freezed
abstract class ShutoffPhoto with _$ShutoffPhoto {
  const factory ShutoffPhoto({
    required String id,
    required String shutoffId,
    String? localId,
    required String userId,
    required String filePath,
    String? thumbnailPath,

    /// See [ShutoffPhotoTypes].
    @Default(ShutoffPhotoTypes.wide) String photoType,
    String? caption,
    int? fileSizeBytes,
    required DateTime createdAt,
  }) = _ShutoffPhoto;

  factory ShutoffPhoto.fromJson(Map<String, dynamic> json) =>
      _$ShutoffPhotoFromJson(json);
}

/// `shutoff_photos.photo_type` values (the column has no CHECK).
abstract final class ShutoffPhotoTypes {
  /// WIDE SHOT.
  static const wide = 'wide';

  /// VALVE CLOSE-UP.
  static const closeup = 'closeup';

  /// Electrical PANEL PHOTO.
  static const panel = 'panel';
}
