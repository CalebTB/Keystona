import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/photos_copy.dart';
import 'package:keystona/features/projects/widgets/panels/photos_panel.dart';
import 'package:keystona/features/projects/widgets/photos/photo_tile.dart';

import '../../../support/responsive_harness.dart';
import 'photos_test_support.dart';

void main() {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('panel fits @ ${viewport.name}, text x$scale', (tester) async {
        final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2', name: 'Shower wall')]);
        await pumpPhotos(
          tester,
          h,
          Scaffold(body: SingleChildScrollView(child: PhotosPanel(project: kProject()))),
          viewport: viewport,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('mosaic of six, See all N photos, Before & after', (tester) async {
    final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2', name: 'Shower wall')]);
    await pumpPhotos(
      tester,
      h,
      Scaffold(body: SingleChildScrollView(child: PhotosPanel(project: kProject()))),
    );
    expect(find.byType(PhotoTile), findsNWidgets(5));
    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text('TILE · DAY 34'), findsOneWidget);
    expect(find.text('See all 5 photos'), findsOneWidget);
    expect(find.text(PhotosCopy.beforeAfter), findsOneWidget);
    // "See all" is centered; the before-and-after row's label is at the left
    final seeAll = tester.getCenter(find.text('See all 5 photos')).dx;
    expect(seeAll, closeTo(tester.view.physicalSize.width / 2, 8));
    expect(tester.getTopLeft(find.text(PhotosCopy.beforeAfter)).dx, lessThan(tester.view.physicalSize.width / 2));
  });

  testWidgets('no photos: catalog empty state with the add action', (tester) async {
    await pumpPhotos(
      tester,
      PhotosHarness(photos: []),
      Scaffold(body: SingleChildScrollView(child: PhotosPanel(project: kProject()))),
    );
    expect(find.text(PhotosCopy.emptyTitle), findsOneWidget);
    expect(find.text(PhotosCopy.emptyAction), findsOneWidget);
  });
}
