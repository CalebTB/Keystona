import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/projects/photos_copy.dart';
import 'package:keystona/features/projects/screens/photo_comparison_screen.dart';
import 'package:keystona/features/projects/widgets/photos/pair_knob.dart';
import 'package:keystona/features/projects/widgets/photos/pair_slider.dart';

import '../../../support/responsive_harness.dart';
import 'photos_test_support.dart';

const _screen = PhotoComparisonScreen(projectId: kPid, pairId: 'pr1');

PhotosHarness _harness() => PhotosHarness(
  photos: [
    ...PhotosHarness.defaultPhotos(),
    kPhoto('c3', DateTime(2026, 10, 2), phase: 'tile', type: 'after'),
  ],
  pairs: [
    kPair('pr1', 'a1', 'c2', name: 'Shower wall'),
    kPair('pr3', 'a2', 'c3', name: 'Floor'),
  ],
);

void main() {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('compare fits @ ${viewport.name}, text x$scale', (
        tester,
      ) async {
        await pumpPhotos(
          tester,
          _harness(),
          _screen,
          viewport: viewport,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('shows the pair, starts in the middle and follows a drag', (
    tester,
  ) async {
    await pumpPhotos(tester, _harness(), _screen);
    expect(find.text('Shower wall'), findsOneWidget);
    expect(find.text('33 days apart'), findsOneWidget);
    expect(find.text(PhotosCopy.dragToCompare), findsOneWidget);
    final box = tester.getRect(find.byType(PairSlider));
    expect(
      tester.getCenter(find.byType(PairKnob)).dx,
      closeTo(box.center.dx, 2),
    );

    // Share left, Set as cover right
    expect(
      tester.getTopLeft(find.text(PhotosCopy.share)).dx,
      lessThan(tester.getTopLeft(find.text(PhotosCopy.setCover)).dx),
    );

    await tester.dragFrom(box.center, Offset(-box.width * 0.5, 0));
    await tester.pump();
    expect(find.text(PhotosCopy.allAfter), findsOneWidget);
    await tester.dragFrom(
      Offset(box.left + 10, box.center.dy),
      Offset(box.width, 0),
    );
    await tester.pump();
    expect(find.text(PhotosCopy.allBefore), findsOneWidget);
    // Let the double-tap window close (C6 adds a double-tap to centre).
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('next / previous move between pairs and reset the divider', (
    tester,
  ) async {
    await pumpPhotos(tester, _harness(), _screen);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Floor'), findsWidgets);
    expect(find.text('30 days apart'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('33 days apart'), findsOneWidget);
  });

  testWidgets('set as cover toggles to "Project cover"', (tester) async {
    final h = _harness();
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.text(PhotosCopy.setCover));
    await tester.pumpAndSettle();
    expect(
      h.projectsRepo.projects.first.coverPhotoPath,
      h.photosRepo.photos.firstWhere((p) => p.id == 'c2').storagePath,
    );
    expect(find.text(PhotosCopy.projectCover), findsOneWidget);
  });

  testWidgets('delete pair offers Undo', (tester) async {
    final h = _harness();
    await pumpPhotos(tester, h, _screen);
    await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PhotosCopy.deletePair));
    await tester.pumpAndSettle();
    expect(h.photosRepo.pairs.map((p) => p.id), ['pr3']);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(h.photosRepo.pairs.length, 2);
    await tester.pump(AuroraMotion.undoDelete);
  });

  testWidgets('unknown pair says so', (tester) async {
    await pumpPhotos(
      tester,
      _harness(),
      const PhotoComparisonScreen(projectId: kPid, pairId: 'nope'),
    );
    expect(find.text(PhotosCopy.compareMissing), findsOneWidget);
  });
}
