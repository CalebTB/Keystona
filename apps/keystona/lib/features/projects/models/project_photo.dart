// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_photo.freezed.dart';
part 'project_photo.g.dart';

/// A photo stored in the `project-photos` bucket and tracked in `project_photos`.
@freezed
abstract class ProjectPhoto with _$ProjectPhoto {
  const factory ProjectPhoto({
    required String id,
    required String projectId,
    required String storagePath,
    /// Signed URL — computed at load time, not persisted.
    String? signedUrl,
    required String photoType,
    String? roomTag,
    String? phaseId,
    /// Legacy pairing id. Pairs now live in `project_photo_pairs`
    /// ([PhotoPair]); do not write this.
    String? pairId,
    String? caption,

    /// Thumbnail path in the same bucket (grids use it, never the original).
    String? thumbnailPath,

    /// Signed URL of [thumbnailPath] — computed at load time, not persisted.
    @JsonKey(includeFromJson: false, includeToJson: false) String? signedThumbUrl,

    /// When the picture was taken (DAY n counts from this).
    DateTime? takenAt,

    /// The journal note this photo is attached to.
    String? noteId,
    required DateTime createdAt,
  }) = _ProjectPhoto;

  factory ProjectPhoto.fromJson(Map<String, dynamic> json) =>
      _$ProjectPhotoFromJson(json);
}

extension ProjectPhotoX on ProjectPhoto {
  /// Taken time, else upload time.
  DateTime get date => takenAt ?? createdAt;
}
