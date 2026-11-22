import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/documents/widgets/upload/camera/camera_capture_moment.dart';
import 'package:keystona/features/documents/widgets/upload/camera/camera_frame_guides.dart';

Widget _frame(Widget child) => MaterialApp(
  home: Center(
    child: SizedBox(
      key: const Key('frame'),
      width: 200,
      height: 250,
      child: child,
    ),
  ),
);

void main() {
  group('C4 corners', () {
    testWidgets('hunting corners sit outside the frame, then snap onto it', (
      tester,
    ) async {
      Widget guides({required bool ready}) =>
          _frame(CameraFrameGuides(ready: ready, hunting: true));
      await tester.pumpWidget(guides(ready: false));
      final frame = tester.getRect(find.byKey(const Key('frame')));
      final corner = find.descendant(
        of: find.byType(CameraFrameGuides),
        matching: find.byType(AnimatedContainer),
      );
      final hunting = tester.getTopLeft(corner.first);
      expect(hunting.dx, lessThan(frame.left), reason: 'hunting: outside');
      expect(hunting.dy, lessThan(frame.top));

      await tester.pumpWidget(guides(ready: true));
      await tester.pump(AuroraMotionUpload.scanSnap * 2);
      final snapped = tester.getTopLeft(corner.first);
      expect(snapped.dx, closeTo(frame.left, 0.5));
      expect(snapped.dy, closeTo(frame.top, 0.5));
    });

    testWidgets('a device with no edge detection never hunts', (tester) async {
      await tester.pumpWidget(_frame(const CameraFrameGuides(ready: false)));
      final frame = tester.getRect(find.byKey(const Key('frame')));
      final corner = find.descendant(
        of: find.byType(CameraFrameGuides),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getTopLeft(corner.first).dx, closeTo(frame.left, 0.5));
    });
  });

  group('C4 capture moment', () {
    late Directory dir;
    late File page;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('capture_moment');
      page = File('${dir.path}/p.png')..writeAsBytesSync(const <int>[]);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Widget moment(int token) =>
        _frame(CameraCaptureMoment(page: page, token: token));

    testWidgets('flash first, then the page straightens, then it is gone', (
      tester,
    ) async {
      await tester.pumpWidget(moment(0));
      expect(find.byKey(const ValueKey('shutter-flash')), findsNothing);

      await tester.pumpWidget(moment(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      final flash = tester.widget<Opacity>(
        find.byKey(const ValueKey('shutter-flash')),
      );
      expect(flash.opacity, greaterThan(0.5));

      // Mid-straighten: still tilted.
      await tester.pump(
        AuroraMotionUpload.scanShutter + const Duration(milliseconds: 100),
      );
      final tilted = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(CameraCaptureMoment),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(tilted.transform.getMaxScaleOnAxis(), isNot(1.0));

      await tester.pump(AuroraMotionUpload.scanStraighten);
      final flat = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(CameraCaptureMoment),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(
        flat.transform.entry(0, 1).abs() + flat.transform.entry(1, 0).abs(),
        lessThan(0.05),
        reason: 'no rotation left once it is straight',
      );

      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Reduce Motion: no flash, no tilt', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: moment(0),
        ),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: moment(1),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byKey(const ValueKey('shutter-flash')), findsNothing);
      await tester.pump(AuroraMotion.fade * 4);
    });
  });
}
