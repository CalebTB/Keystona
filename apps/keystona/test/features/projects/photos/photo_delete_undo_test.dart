import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/providers/project_photos_provider.dart';
import 'package:keystona/features/projects/providers/project_photos_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';

import 'photos_test_support.dart';

void main() {
  ProviderContainer containerFor(PhotosHarness h) {
    final c = ProviderContainer(
      overrides: [
        projectPhotosRepositoryProvider.overrideWithValue(h.photosRepo),
        projectsRepositoryProvider.overrideWithValue(h.projectsRepo),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('photo delete + Undo', () {
    test('Undo brings back the before photo AND its pair', () async {
      final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2', name: 'Tub')]);
      final c = containerFor(h);
      final notifier = c.read(projectPhotosProvider(kPid).notifier);
      await c.read(projectPhotosProvider(kPid).future);
      final photo = h.photosRepo.photos.firstWhere((p) => p.id == 'a1');

      final deleted = await notifier.remove(photo);
      expect(h.photosRepo.pairs, isEmpty, reason: 'the pair cascades away');

      await notifier.restore(deleted);
      expect(h.photosRepo.photos.any((p) => p.id == 'a1'), isTrue);
      expect(h.photosRepo.pairs.single.id, 'pr1');
      expect(h.photosRepo.pairs.single.name, 'Tub');
      expect(
        h.photosRepo.restoredSortOrder,
        3,
        reason: 'sort_order travels with the snapshot',
      );
    });

    test('Undo re-attaches the after photo to a surviving pair', () async {
      final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2')]);
      final c = containerFor(h);
      final notifier = c.read(projectPhotosProvider(kPid).notifier);
      await c.read(projectPhotosProvider(kPid).future);
      final photo = h.photosRepo.photos.firstWhere((p) => p.id == 'c2');

      final deleted = await notifier.remove(photo);
      expect(h.photosRepo.pairs.single.afterPhotoId, isNull);

      await notifier.restore(deleted);
      expect(h.photosRepo.pairs.single.afterPhotoId, 'c2');
    });

    test('deleting the cover photo clears the project cover', () async {
      final h = PhotosHarness();
      final photo = h.photosRepo.photos.firstWhere((p) => p.id == 'a2');
      await h.projectsRepo.setCoverPhoto(kPid, photo.storagePath);
      final c = containerFor(h);
      final notifier = c.read(projectPhotosProvider(kPid).notifier);
      await c.read(projectPhotosProvider(kPid).future);

      await notifier.remove(photo);
      expect((await h.projectsRepo.getProject(kPid))!.coverPhotoPath, isNull);
    });

    test('deleting another photo leaves the cover alone', () async {
      final h = PhotosHarness();
      final cover = h.photosRepo.photos.firstWhere((p) => p.id == 'a2');
      await h.projectsRepo.setCoverPhoto(kPid, cover.storagePath);
      final c = containerFor(h);
      final notifier = c.read(projectPhotosProvider(kPid).notifier);
      await c.read(projectPhotosProvider(kPid).future);

      await notifier.remove(
        h.photosRepo.photos.firstWhere((p) => p.id == 'b1'),
      );
      expect(
        (await h.projectsRepo.getProject(kPid))!.coverPhotoPath,
        cover.storagePath,
      );
    });
  });
}
