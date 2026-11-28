import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/photo_pair.dart';
import 'project_photos_repository_provider.dart';

part 'photo_pairs_provider.g.dart';

/// Before / after pairs of one project, newest first. Same optimistic rules
/// as the photos provider.
@riverpod
class ProjectPairsNotifier extends _$ProjectPairsNotifier {
  @override
  Future<List<PhotoPair>> build(String projectId) =>
      ref.watch(projectPhotosRepositoryProvider).listPairs(projectId);

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Empty once the provider is disposed: a write that finishes after its
  /// screen left must not touch `state` (Riverpod 3.4 throws).
  List<PhotoPair> get _current =>
      (ref.mounted ? state.value : null) ?? const [];

  void _set(List<PhotoPair> list) {
    if (ref.mounted) state = AsyncData(list);
  }

  Future<PhotoPair> create({
    required String beforePhotoId,
    String? afterPhotoId,
    String? name,
  }) async {
    final pair = await ref
        .read(projectPhotosRepositoryProvider)
        .createPair(
          projectId,
          beforePhotoId: beforePhotoId,
          afterPhotoId: afterPhotoId,
          name: name,
        );
    _set([pair, ..._current]);
    return pair;
  }

  Future<void> edit(String pairId, Map<String, dynamic> data) async {
    final saved = await ref
        .read(projectPhotosRepositoryProvider)
        .updatePair(pairId, data);
    _set([
      for (final p in _current)
        if (p.id == pairId) saved else p,
    ]);
  }

  Future<void> rename(String pairId, String name) async {
    final before = _current;
    _set([
      for (final p in before)
        if (p.id == pairId) p.copyWith(name: name) else p,
    ]);
    try {
      await ref.read(projectPhotosRepositoryProvider).updatePair(pairId, {
        'name': name,
      });
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  Future<void> remove(PhotoPair pair) async {
    final before = _current;
    _set([
      for (final p in before)
        if (p.id != pair.id) p,
    ]);
    try {
      await ref.read(projectPhotosRepositoryProvider).deletePair(pair.id);
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  /// Undo of [remove].
  Future<void> restore(PhotoPair pair) async {
    final back = await ref
        .read(projectPhotosRepositoryProvider)
        .restorePair(pair);
    final list = [..._current, back]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _set(list);
  }
}
