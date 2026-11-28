import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_photo.dart';
import '../services/photo_capture_service.dart';
import '../repositories/project_photos_repository.dart';
import '../repositories/projects_repository.dart';
import 'photo_context_provider.dart';
import 'photo_pairs_provider.dart';
import 'project_photos_repository_provider.dart';
import 'projects_repository_provider.dart';

part 'project_photos_provider.g.dart';

/// Photos of one project, newest first, with signed URLs. Writes are
/// optimistic: the list changes first, the repository after, and a failure
/// puts the old list back and rethrows (the UI shows the snackbar).
@riverpod
class ProjectPhotosNotifier extends _$ProjectPhotosNotifier {
  @override
  Future<List<ProjectPhoto>> build(String projectId) =>
      ref.watch(projectPhotosRepositoryProvider).listPhotos(projectId);

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Empty once the provider is disposed: a write that finishes after its
  /// screen left must not touch `state` (Riverpod 3.4 throws).
  List<ProjectPhoto> get _current =>
      (ref.mounted ? state.value : null) ?? const [];

  void _sorted(List<ProjectPhoto> list) {
    if (!ref.mounted) return;
    state = AsyncData(list..sort((a, b) => b.date.compareTo(a.date)));
  }

  /// Uploads a captured photo and puts it in the list.
  Future<ProjectPhoto> add(
    CapturedPhoto photo, {
    required String photoType,
    String? phaseId,
  }) async {
    final saved = await ref
        .read(projectPhotosRepositoryProvider)
        .uploadPhoto(
          projectId,
          bytes: photo.bytes,
          thumbnailBytes: photo.thumbnail,
          fileName: photo.fileName,
          photoType: photoType,
          phaseId: phaseId,
          takenAt: photo.takenAt,
        );
    _sorted([..._current, saved]);
    return saved;
  }

  /// Sets or clears the caption.
  Future<void> setCaption(String photoId, String? caption) async {
    final before = _current;
    final clean = (caption == null || caption.trim().isEmpty)
        ? null
        : caption.trim();
    state = AsyncData([
      for (final p in before)
        if (p.id == photoId) p.copyWith(caption: clean) else p,
    ]);
    try {
      await ref.read(projectPhotosRepositoryProvider).updatePhoto(photoId, {
        'caption': clean,
      });
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Removes the photo row (Undo = [restore]). Files stay until [purge].
  Future<DeletedPhoto> remove(ProjectPhoto photo) async {
    final before = _current;
    state = AsyncData([
      for (final p in before)
        if (p.id != photo.id) p,
    ]);
    final photos = ref.read(projectPhotosRepositoryProvider);
    final projects = ref.read(projectsRepositoryProvider);
    final container = ref.container;
    final DeletedPhoto deleted;
    try {
      deleted = await photos.deletePhoto(photo);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
    container.invalidate(projectPairsProvider(projectId));
    await _clearCoverIf(photo, projects, container);
    return deleted;
  }

  /// A deleted photo must not stay the project's cover (the path would
  /// point at a file that is about to go).
  Future<void> _clearCoverIf(
    ProjectPhoto photo,
    ProjectsRepository projects,
    ProviderContainer container,
  ) async {
    try {
      final project = await projects.getProject(projectId);
      if (project?.coverPhotoPath != photo.storagePath) return;
      await projects.setCoverPhoto(projectId, null);
      container.invalidate(photoProjectProvider(projectId));
    } catch (_) {
      // note: a stale cover path only shows an empty cover; not worth failing the delete
    }
  }

  /// Undo of [remove].
  Future<void> restore(DeletedPhoto deleted) async {
    final photos = ref.read(projectPhotosRepositoryProvider);
    final container = ref.container;
    try {
      await future;
    } catch (_) {
      // a failed list load must not block the undo
    }
    final back = await photos.restorePhoto(deleted);
    _sorted([..._current, back]);
    container.invalidate(projectPairsProvider(projectId));
  }

  /// Deletes the files once the Undo window is over. Never blocks the UI.
  Future<void> purge(ProjectPhoto photo) async {
    try {
      await ref.read(projectPhotosRepositoryProvider).purgePhotoFiles(photo);
    } catch (_) {
      // note: orphaned files are harmless; a cleanup job can sweep them
    }
  }
}
