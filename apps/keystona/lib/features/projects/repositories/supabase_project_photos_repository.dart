import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/photo_pair.dart';
import '../models/project_photo.dart';
import 'project_photos_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectPhotosRepository implements ProjectPhotosRepository {
  SupabaseProjectPhotosRepository(this._ctx);

  static const bucket = 'project-photos';
  static const _signedUrlSeconds = 3600;

  final ProjectsContext _ctx;

  @override
  Future<List<ProjectPhoto>> listPhotos(String projectId, {int? limit}) async {
    var query = _ctx.client
        .from('project_photos')
        .select(ProjectsColumns.photo)
        .eq('project_id', projectId);
    var ordered = query
        .order('taken_at', ascending: false, nullsFirst: false)
        .order('created_at', ascending: false);
    final rows = await (limit == null ? ordered : ordered.limit(limit));
    final photos = ProjectsContext.rows(
      rows,
    ).map(ProjectPhoto.fromJson).toList();
    return _withUrls(photos);
  }

  Future<List<ProjectPhoto>> _withUrls(List<ProjectPhoto> photos) async {
    if (photos.isEmpty) return photos;
    final urls = await signUrls([
      for (final p in photos) ...[
        p.storagePath,
        if (p.thumbnailPath != null) p.thumbnailPath!,
      ],
    ]);
    return [
      for (final p in photos)
        p.copyWith(
          signedUrl: urls[p.storagePath],
          signedThumbUrl: urls[p.thumbnailPath ?? p.storagePath],
        ),
    ];
  }

  @override
  Future<int> countPhotos(String projectId) async {
    final rows = await _ctx.client
        .from('project_photos')
        .select('id')
        .eq('project_id', projectId);
    return (rows as List).length;
  }

  @override
  Future<Map<String, String>> signUrls(List<String> storagePaths) async {
    final paths = storagePaths.toSet().toList();
    if (paths.isEmpty) return {};
    final signed = await _ctx.client.storage
        .from(bucket)
        .createSignedUrls(paths, _signedUrlSeconds);
    return {
      for (final s in signed)
        if (s.signedUrl.isNotEmpty) s.path: s.signedUrl,
    };
  }

  @override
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
  }) async {
    final userId = _ctx.userId();
    final project = await _ctx.client
        .from('projects')
        .select('property_id')
        .eq('id', projectId)
        .single();
    final propertyId = project['property_id'] as String;
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? 'jpg' : fileName.substring(dot + 1).toLowerCase();
    final base = const Uuid().v4();
    final folder = '$userId/$propertyId/$projectId';
    final path = '$folder/$base.$ext';
    final thumbPath = thumbnailBytes == null
        ? null
        : '$folder/thumb_$base.$ext';

    final storage = _ctx.client.storage.from(bucket);
    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType),
    );
    try {
      if (thumbPath != null) {
        await storage.uploadBinary(
          thumbPath,
          thumbnailBytes!,
          fileOptions: FileOptions(contentType: contentType),
        );
      }
      final row = await _ctx.client
          .from('project_photos')
          .insert(
            normalizeWrite({
              'project_id': projectId,
              'user_id': userId,
              'storage_path': path,
              'thumbnail_path': thumbPath,
              'photo_type': photoType,
              'phase_id': phaseId,
              'room_tag': roomTag,
              'caption': caption,
              'taken_at': takenAt ?? DateTime.now(),
              'note_id': noteId,
            }),
          )
          .select(ProjectsColumns.photo)
          .single();
      return (await _withUrls([ProjectPhoto.fromJson(row)])).first;
    } catch (_) {
      await _removeQuietly([path, ?thumbPath]);
      rethrow;
    }
  }

  static const _protected = {
    'id',
    'user_id',
    'project_id',
    'storage_path',
    'thumbnail_path',
  };

  @override
  Future<ProjectPhoto> updatePhoto(
    String photoId,
    Map<String, dynamic> data,
  ) async {
    final row = await _ctx.client
        .from('project_photos')
        .update(
          normalizeWrite({
            for (final e in data.entries)
              if (!_protected.contains(e.key)) e.key: e.value,
          }),
        )
        .eq('id', photoId)
        .select(ProjectsColumns.photo)
        .single();
    return ProjectPhoto.fromJson(row);
  }

  @override
  Future<DeletedPhoto> deletePhoto(ProjectPhoto photo) async {
    // Read what the delete will take with it BEFORE deleting: the pair rows
    // that reference the photo (before: cascades, after: set to null) and
    // the photo's sort_order.
    final pairRows = await _ctx.client
        .from('project_photo_pairs')
        .select(ProjectsColumns.pair)
        .or('before_photo_id.eq.${photo.id},after_photo_id.eq.${photo.id}');
    final photoRow = await _ctx.client
        .from('project_photos')
        .select('sort_order')
        .eq('id', photo.id)
        .maybeSingle();
    final pairs = ProjectsContext.rows(
      pairRows,
    ).map(PhotoPair.fromJson).toList();
    final sortOrder = (photoRow?['sort_order'] as num?)?.toInt() ?? 0;
    await _ctx.client.from('project_photos').delete().eq('id', photo.id);
    return DeletedPhoto(photo: photo, sortOrder: sortOrder, pairs: pairs);
  }

  @override
  Future<ProjectPhoto> restorePhoto(DeletedPhoto deleted) async {
    final photo = deleted.photo;
    final row = await _ctx.client
        .from('project_photos')
        .insert(
          normalizeWrite({
            'id': photo.id,
            'project_id': photo.projectId,
            'user_id': _ctx.userId(),
            'storage_path': photo.storagePath,
            'thumbnail_path': photo.thumbnailPath,
            'photo_type': photo.photoType,
            'phase_id': photo.phaseId,
            'room_tag': photo.roomTag,
            'caption': photo.caption,
            'taken_at': photo.takenAt,
            'note_id': photo.noteId,
            'pair_id': photo.pairId,
            'sort_order': deleted.sortOrder,
          }),
        )
        .select(ProjectsColumns.photo)
        .single();
    // The photo must exist before pairs can point at it again.
    for (final pair in deleted.pairs) {
      if (pair.beforePhotoId == photo.id) {
        // Cascaded away with the photo: re-create the same row.
        await _ctx.client
            .from('project_photo_pairs')
            .insert(
              normalizeWrite({
                'id': pair.id,
                'project_id': pair.projectId,
                'user_id': _ctx.userId(),
                'before_photo_id': pair.beforePhotoId,
                'after_photo_id': pair.afterPhotoId,
                'name': pair.name,
                'created_at': pair.createdAt,
              }),
            );
      } else {
        // The photo was the after: the pair survived with a null after.
        await _ctx.client
            .from('project_photo_pairs')
            .update({'after_photo_id': photo.id})
            .eq('id', pair.id);
      }
    }
    return (await _withUrls([ProjectPhoto.fromJson(row)])).first;
  }

  @override
  Future<void> purgePhotoFiles(ProjectPhoto photo) =>
      _removeQuietly([photo.storagePath, ?photo.thumbnailPath]);

  Future<void> _removeQuietly(List<String> paths) async {
    try {
      await _ctx.client.storage.from(bucket).remove(paths);
    } catch (_) {
      // note: orphaned files are harmless; the row is already gone.
    }
  }

  @override
  Future<Map<String, List<ProjectPhoto>>> photosByNote(String projectId) async {
    final rows = await _ctx.client
        .from('project_photos')
        .select(ProjectsColumns.photo)
        .eq('project_id', projectId)
        .not('note_id', 'is', null)
        .order('created_at', ascending: true);
    final photos = await _withUrls(
      ProjectsContext.rows(rows).map(ProjectPhoto.fromJson).toList(),
    );
    final byNote = <String, List<ProjectPhoto>>{};
    for (final p in photos) {
      byNote.putIfAbsent(p.noteId!, () => []).add(p);
    }
    return byNote;
  }

  // ── Pairs ────────────────────────────────────────────────────────────────

  @override
  Future<List<PhotoPair>> listPairs(String projectId) async {
    final rows = await _ctx.client
        .from('project_photo_pairs')
        .select(ProjectsColumns.pair)
        .eq('project_id', projectId)
        .order('created_at', ascending: false);
    return ProjectsContext.rows(rows).map(PhotoPair.fromJson).toList();
  }

  Future<void> _tag(String photoId, String type) async {
    await _ctx.client
        .from('project_photos')
        .update({'photo_type': type})
        .eq('id', photoId);
  }

  @override
  Future<PhotoPair> createPair(
    String projectId, {
    required String beforePhotoId,
    String? afterPhotoId,
    String? name,
  }) async {
    final row = await _ctx.client
        .from('project_photo_pairs')
        .insert({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'before_photo_id': beforePhotoId,
          'after_photo_id': afterPhotoId,
          'name': name,
        })
        .select(ProjectsColumns.pair)
        .single();
    await _tag(beforePhotoId, 'before');
    if (afterPhotoId != null) await _tag(afterPhotoId, 'after');
    return PhotoPair.fromJson(row);
  }

  @override
  Future<PhotoPair> updatePair(String pairId, Map<String, dynamic> data) async {
    final clean = {
      for (final e in data.entries)
        if (const {'name', 'before_photo_id', 'after_photo_id'}.contains(e.key))
          e.key: e.value,
    };
    final row = await _ctx.client
        .from('project_photo_pairs')
        .update(clean)
        .eq('id', pairId)
        .select(ProjectsColumns.pair)
        .single();
    final pair = PhotoPair.fromJson(row);
    if (clean.containsKey('before_photo_id')) {
      await _tag(pair.beforePhotoId, 'before');
    }
    if (clean.containsKey('after_photo_id') && pair.afterPhotoId != null) {
      await _tag(pair.afterPhotoId!, 'after');
    }
    return pair;
  }

  @override
  Future<void> deletePair(String pairId) async {
    await _ctx.client.from('project_photo_pairs').delete().eq('id', pairId);
  }

  @override
  Future<PhotoPair> restorePair(PhotoPair pair) async {
    final row = await _ctx.client
        .from('project_photo_pairs')
        .insert({
          'id': pair.id,
          'project_id': pair.projectId,
          'user_id': _ctx.userId(),
          'before_photo_id': pair.beforePhotoId,
          'after_photo_id': pair.afterPhotoId,
          'name': pair.name,
        })
        .select(ProjectsColumns.pair)
        .single();
    return PhotoPair.fromJson(row);
  }
}
