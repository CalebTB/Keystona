// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo_pair.freezed.dart';
part 'photo_pair.g.dart';

/// A before / after pair (`project_photo_pairs`). A pair without
/// [afterPhotoId] is pending ("AFTER NEEDED").
@freezed
abstract class PhotoPair with _$PhotoPair {
  const PhotoPair._();

  const factory PhotoPair({
    required String id,
    required String projectId,
    required String userId,
    required String beforePhotoId,
    String? afterPhotoId,
    String? name,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _PhotoPair;

  factory PhotoPair.fromJson(Map<String, dynamic> json) =>
      _$PhotoPairFromJson(json);

  bool get isPending => afterPhotoId == null;
}
