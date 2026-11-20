import 'dart:typed_data';

import '../models/photo_pair.dart';
import '../models/project_photo.dart';

/// Data access for project photos and before / after pairs.
///
/// Files live in the private bucket `project-photos` at
/// `{userId}/{propertyId}/{projectId}/{filename}` (a DB trigger rejects other
/// paths). Photos, pairs are HARD deleted; Undo = re-insert. Deleting a photo
/// is two steps so Undo works: [deletePhoto] removes the row only, and
/// [purgePhotoFiles] removes the files after the Undo window.
/// What a photo delete took with it, so Undo can put everything back: the
/// photo row (with its `pair_id`), its `sort_order`, and every before / after
/// pair that referenced it (`before_photo_id` cascades, `after_photo_id`
/// is set to null).
class DeletedPhoto {
  const DeletedPhoto({
    required this.photo,
    this.sortOrder = 0,
    this.pairs = const [],
  });

  final ProjectPhoto photo;
  final int sortOrder;

  /// The pair rows as they were before the delete.
  final List<PhotoPair> pairs;
}

abstract interface class ProjectPhotosRepository {
  /// Photos newest first (taken_at, else created), each with a signed URL for
  /// the original and the thumbnail, all signed in ONE batch call. [limit]
  /// caps the rows (for the 6-tile mosaic).
  Future<List<ProjectPhoto>> listPhotos(String projectId, {int? limit});

  /// How many photos the project has (the "Photos - 24" label).
  Future<int> countPhotos(String projectId);

  /// Signs storage paths of this bucket in one batch: path -> URL.
  Future<Map<String, String>> signUrls(List<String> storagePaths);

  /// Uploads the file (and a thumbnail when given) and inserts the row.
  Future<ProjectPhoto> uploadPhoto(
    String projectId, {
    required Uint8List bytes,
    required String fileName,
    Uint8List? thumbnailBytes,
    String contentType = 'image/jpeg',
    String photoType = 'progress',
    String? phaseId,
    String? roomTag,
    String? caption,
    DateTime? takenAt,
    String? noteId,
  });

  /// Updates the given columns (`photo_type`, `caption`, `room_tag`,
  /// `phase_id`, `note_id`, `taken_at`).
  Future<ProjectPhoto> updatePhoto(String photoId, Map<String, dynamic> data);

  /// Removes the photo's row (pairs that used it change as the DB defines:
  /// a pair loses its after, a pair of the before is deleted). The files stay
  /// until [purgePhotoFiles]. Returns what Undo needs ([restorePhoto]).
  Future<DeletedPhoto> deletePhoto(ProjectPhoto photo);

  /// Undo of [deletePhoto]: re-inserts the row (same id, paths, `pair_id`,
  /// `sort_order`) and re-creates the pairs that referenced it.
  Future<ProjectPhoto> restorePhoto(DeletedPhoto deleted);

  /// Removes the original and thumbnail files from storage.
  Future<void> purgePhotoFiles(ProjectPhoto photo);

  /// Photos attached to journal notes: note id -> photos (thumbnails signed).
  Future<Map<String, List<ProjectPhoto>>> photosByNote(String projectId);

  // ── Pairs ────────────────────────────────────────────────────────────────

  /// Pairs newest first. A pair without an after is pending.
  Future<List<PhotoPair>> listPairs(String projectId);

  /// Creates a pair and tags the photos (`photo_type` before / after).
  Future<PhotoPair> createPair(
    String projectId, {
    required String beforePhotoId,
    String? afterPhotoId,
    String? name,
  });

  /// Updates `name`, `before_photo_id`, `after_photo_id`; tags follow.
  Future<PhotoPair> updatePair(String pairId, Map<String, dynamic> data);

  Future<void> deletePair(String pairId);

  /// Undo of [deletePair] (re-insert with the old id).
  Future<PhotoPair> restorePair(PhotoPair pair);
}
