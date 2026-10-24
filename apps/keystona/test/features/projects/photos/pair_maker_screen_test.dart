import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/photos_copy.dart';
import 'package:keystona/features/projects/screens/pair_maker_screen.dart';
import 'package:keystona/features/projects/widgets/photos/pair_knob.dart';
import 'package:keystona/features/projects/widgets/photos/pair_maker_header.dart';
import 'package:keystona/features/projects/widgets/photos/pair_slider.dart';
import 'package:keystona/features/projects/widgets/photos/photo_tile.dart';

import '../../../support/responsive_harness.dart';
import 'photos_test_support.dart';

const _new = PairMakerScreen(projectId: kPid);

Finder _go(String label) => find.descendant(
      of: find.byType(PairMakerHeader),
      matching: find.text(label),
    );

void main() {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('pair maker fits @ ${viewport.name}, text x$scale', (tester) async {
        final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2', name: 'Shower wall')]);
        await pumpPhotos(
          tester,
          h,
          const PairMakerScreen(projectId: kPid, pairId: 'pr1'),
          viewport: viewport,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text(PhotosCopy.fade));
        await tester.pumpAndSettle();
        await tester.tap(find.text(PhotosCopy.fade));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('before, then after (early photos dimmed), then line up and save', (tester) async {
    final h = PhotosHarness();
    final router = await pumpPhotos(tester, h, _new);
    // header: Cancel left, Next right and disabled
    final size = tester.view.physicalSize;
    expect(tester.getTopLeft(find.text(PhotosCopy.cancel)).dx, lessThan(size.width * 0.3));
    expect(tester.getTopRight(_go(PhotosCopy.next)).dx, greaterThan(size.width * 0.7));
    expect(find.text(PhotosCopy.pickBeforePrompt), findsOneWidget);

    // pick the Aug 31 photo as the before: moves to AFTER
    await tester.tap(find.byType(PhotoTile).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Only photos taken after'), findsOneWidget);
    expect(find.text(PhotosCopy.takeAfterNow), findsOneWidget);

    // Next stays off until an after is picked
    await tester.tap(_go(PhotosCopy.next));
    await tester.pumpAndSettle();
    expect(find.text(PhotosCopy.pickBeforePrompt), findsNothing);
    expect(find.text(PhotosCopy.savePair), findsNothing);

    await tester.tap(find.byType(PhotoTile).first);
    await tester.pumpAndSettle();
    await tester.tap(_go(PhotosCopy.next));
    await tester.pumpAndSettle();
    expect(find.text(PhotosCopy.savePair), findsOneWidget);

    // Save needs a name
    await tester.tap(_go(PhotosCopy.savePair));
    await tester.pumpAndSettle();
    expect(h.photosRepo.pairs, isEmpty);
    await tester.enterText(find.byType(TextField), 'Shower wall');
    await tester.pump();
    await tester.tap(_go(PhotosCopy.savePair));
    await tester.pumpAndSettle();
    expect(h.photosRepo.pairs.single.name, 'Shower wall');
    expect(h.photosRepo.pairs.single.afterPhotoId, isNotNull);
    expect(find.text('home'), findsOneWidget);
    router.go('/');
  });

  testWidgets('"Take the after now" uses the camera and picks that photo', (tester) async {
    final h = PhotosHarness();
    await pumpPhotos(tester, h, _new);
    await tester.tap(find.byType(PhotoTile).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(PhotosCopy.takeAfterNow));
    await tester.pumpAndSettle();
    expect(h.capture.cameraCalls, 1);
    expect(h.photosRepo.photos.last.photoType, 'after');
    expect(_go(PhotosCopy.next), findsOneWidget);
  });

  testWidgets('pending pair opens at AFTER with its before in the slot', (tester) async {
    final h = PhotosHarness(pairs: [kPair('pr2', 'a1', null, name: 'Vanity wall')]);
    await pumpPhotos(tester, h, const PairMakerScreen(projectId: kPid, pairId: 'pr2'));
    expect(find.textContaining('Only photos taken after Aug 31'), findsOneWidget);
    expect(find.text(PhotosCopy.beforeDay(1)), findsOneWidget);
  });

  testWidgets('line up: dragging moves the divider to the finger', (tester) async {
    final h = PhotosHarness(pairs: [kPair('pr1', 'a1', 'c2', name: 'Shower wall')]);
    await pumpPhotos(tester, h, const PairMakerScreen(projectId: kPid, pairId: 'pr1'));
    final box = tester.getRect(find.byType(PairSlider));
    final start = tester.getCenter(find.byType(PairKnob)).dx;
    expect(start, closeTo(box.center.dx, 2));
    final target = Offset(box.left + box.width * 0.2, box.center.dy);
    await tester.dragFrom(box.center, target - box.center);
    await tester.pump();
    expect(tester.getCenter(find.byType(PairKnob)).dx, closeTo(target.dx, 4));
    // fade mode hides the divider
    await tester.tap(find.text(PhotosCopy.fade));
    await tester.pumpAndSettle();
    expect(find.byType(PairKnob), findsNothing);
  });
}
