import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/projects/photos_copy.dart';
import 'package:keystona/features/projects/screens/project_photos_screen.dart';
import 'package:keystona/features/projects/widgets/photos/photo_tile.dart';
import 'package:keystona/features/projects/widgets/photos/photos_add_pill.dart';

import '../../../support/responsive_harness.dart';
import 'photos_test_support.dart';

const _screen = ProjectPhotosScreen(projectId: kPid);

void main() {
  testWidgets('pull to refresh is the arch', (tester) async {
    await pumpPhotos(tester, PhotosHarness(), _screen);
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
  });

  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      for (final view in ['Grid', 'Pairs', 'Timeline']) {
        testWidgets('$view view fits @ ${viewport.name}, text x$scale', (
          tester,
        ) async {
          final h = PhotosHarness(
            pairs: [
              kPair('pr1', 'a1', 'c2', name: 'Shower wall'),
              kPair('pr2', 'a2', null, name: 'Vanity wall'),
            ],
          );
          await pumpPhotos(
            tester,
            h,
            _screen,
            viewport: viewport,
            textScale: scale,
          );
          await tester.tap(
            find.textContaining(view == 'Pairs' ? 'Pairs' : view).first,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('header: Add pill at the right edge, back label at the left', (
    tester,
  ) async {
    await pumpPhotos(tester, PhotosHarness(), _screen);
    final size = tester.view.physicalSize;
    expect(
      tester.getTopRight(find.byType(PhotosAddPill)).dx,
      lessThanOrEqualTo(size.width),
    );
    expect(
      tester.getTopRight(find.byType(PhotosAddPill)).dx,
      greaterThan(size.width * 0.7),
    );
    expect(
      tester.getTopLeft(find.text('Bath renovation').first).dx,
      lessThan(size.width * 0.3),
    );
    expect(find.text('Photos'), findsWidgets);
    expect(find.text('5 PHOTOS · 0 PAIRS · AUG 31 – OCT 3'), findsOneWidget);
  });

  testWidgets('grid: phases newest first with an empty upcoming phase', (
    tester,
  ) async {
    await pumpPhotos(tester, PhotosHarness(), _screen);
    expect(find.text('TILE & FIXTURES · NOW'), findsOneWidget);
    expect(find.text(PhotosCopy.emptyPhase), findsOneWidget);
    final tile = tester.getTopLeft(find.text('TILE & FIXTURES · NOW')).dy;
    final demo = tester.getTopLeft(find.text('DEMO & PREP')).dy;
    expect(tile, lessThan(demo));
    expect(find.byType(PhotoTile), findsNWidgets(5));
  });

  testWidgets('view toggle switches to pairs and the timeline', (tester) async {
    final h = PhotosHarness(
      pairs: [
        kPair('pr1', 'a1', 'c2', name: 'Shower wall'),
        kPair('pr2', 'a2', null, name: 'Vanity wall'),
      ],
    );
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.text('Pairs · 2'));
    await tester.pumpAndSettle();
    expect(find.text('Shower wall'), findsOneWidget);
    expect(find.text('33 DAYS'), findsOneWidget);
    expect(find.text(PhotosCopy.afterNeeded), findsOneWidget);
    expect(find.text(PhotosCopy.makePair), findsOneWidget);
    // gap sits at the right edge of its row, name at the left
    final name = tester.getTopLeft(find.text('Shower wall')).dx;
    final gap = tester.getTopRight(find.text('33 DAYS')).dx;
    expect(name, lessThan(gap));
    expect(gap, greaterThan(tester.view.physicalSize.width * 0.7));

    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.text('OCT 3 · DAY 34'), findsOneWidget);
    expect(find.text('AUG 31 · DAY 1'), findsOneWidget);
  });

  testWidgets('a finished pair opens the slider, a pending one the maker', (
    tester,
  ) async {
    final h = PhotosHarness(
      pairs: [
        kPair('pr1', 'a1', 'c2', name: 'Shower wall'),
        kPair('pr2', 'a2', null, name: 'Vanity wall'),
      ],
    );
    final router = await pumpPhotos(tester, h, _screen);
    await tester.tap(find.text('Pairs · 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vanity wall'));
    await tester.pumpAndSettle();
    expect(find.text('edit pr2'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shower wall'));
    await tester.pumpAndSettle();
    expect(find.text('compare pr1'), findsOneWidget);
  });

  testWidgets('"Make a pair" opens the maker', (tester) async {
    await pumpPhotos(tester, PhotosHarness(), _screen);
    await tester.tap(find.text('Pairs · 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PhotosCopy.makePair));
    await tester.pumpAndSettle();
    expect(find.text('new pair'), findsOneWidget);
  });

  testWidgets('empty project shows the catalog empty state', (tester) async {
    await pumpPhotos(tester, PhotosHarness(photos: []), _screen);
    expect(find.text(PhotosCopy.emptyTitle), findsOneWidget);
    expect(find.text(PhotosCopy.emptyAction), findsOneWidget);
  });

  testWidgets('error shows retry', (tester) async {
    final h = PhotosHarness()..photosRepo.failWith = Exception('x');
    await pumpPhotos(tester, h, _screen);
    expect(find.text(PhotosCopy.loadError), findsOneWidget);
    h.photosRepo.failWith = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoTile), findsWidgets);
  });

  testWidgets('add: choose Before + camera uploads into the current phase', (
    tester,
  ) async {
    final h = PhotosHarness();
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.byType(PhotosAddPill));
    await tester.pumpAndSettle();
    expect(find.text(PhotosCopy.addTitle), findsOneWidget);
    await tester.tap(find.text(PhotosCopy.typeBefore));
    await tester.pump();
    await tester.tap(find.text(PhotosCopy.addCamera));
    await tester.pumpAndSettle();
    expect(h.capture.cameraCalls, 1);
    final added = h.photosRepo.photos.last;
    expect(added.photoType, 'before');
    expect(added.phaseId, 'tile');
    expect(find.text(PhotosCopy.photoAdded), findsOneWidget);
  });

  testWidgets('offline: add says so and uploads nothing', (tester) async {
    final h = PhotosHarness()..online = false;
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.byType(PhotosAddPill));
    await tester.pumpAndSettle();
    expect(find.text(PhotosCopy.offline), findsOneWidget);
    expect(h.capture.cameraCalls, 0);
  });

  testWidgets(
    'delete from the viewer: Undo brings the photo back, files stay',
    (tester) async {
      final h = PhotosHarness();
      await pumpPhotos(tester, h, _screen);
      await tester.tap(find.byType(PhotoTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(PhotosCopy.delete));
      await tester.pumpAndSettle();
      expect(h.photosRepo.photos.length, 4);
      expect(find.text(PhotosCopy.photoDeleted), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(h.photosRepo.photos.length, 5);
      await tester.pump(AuroraMotion.undoDelete);
      expect(h.photosRepo.purged, isEmpty);
    },
  );

  testWidgets('delete without Undo purges the files after the window', (
    tester,
  ) async {
    final h = PhotosHarness();
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.byType(PhotoTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(PhotosCopy.delete));
    await tester.pumpAndSettle();
    expect(h.photosRepo.purged, isEmpty);
    await tester.pump(AuroraMotion.undoDelete + const Duration(seconds: 1));
    expect(h.photosRepo.purged, isNotEmpty);
  });
}
