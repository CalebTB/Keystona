import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/sheets/aurora_sheet_route.dart';
import 'package:keystona/core/motion/sheets/sheet_depth.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_sheet.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';

import '../../../support/motion_harness.dart';

const _openButton = Key('open');
const _sheetBody = Key('sheet-body');

void main() {
  setUp(SheetDepth.reset);
  tearDown(SheetDepth.reset);

  Future<void> pumpApp(
    WidgetTester tester, {
    bool reduceMotion = false,
    Future<Object?> Function(BuildContext)? open,
  }) async {
    await tester.pumpWidget(
      motionApp(
        SheetDepthScaler(
          child: Builder(
            builder: (context) => TextButton(
              key: _openButton,
              onPressed: () => unawaited(
                (open ??
                    (c) => AuroraSheet.showAuto<void>(
                      c,
                      child: const SizedBox(key: _sheetBody, height: 120),
                    ))(context),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        reduceMotion: reduceMotion,
      ),
    );
  }

  double sheetTop(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_sheetBody)).dy;

  testWidgets('opens over 420 ms: about halfway at 210, settled by 420', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pump(); // route pushed, controller starts
    await tester.pump(const Duration(milliseconds: 210));
    final route = ModalRoute.of(tester.element(find.byKey(_sheetBody)))!;
    expect(route.animation!.value, closeTo(0.5, 0.05));
    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final midTop = sheetTop(tester);
    expect(midTop, lessThan(screen)); // on its way up
    expect(midTop, greaterThan(screen - 200)); // but not there yet

    await tester.pump(const Duration(milliseconds: 211));
    expect(route.animation!.status, AnimationStatus.completed);
    expect(SheetDepth.progress.value, closeTo(1, 0.001));
    expect(sheetTop(tester), lessThan(midTop));
  });

  testWidgets('closes within 280 ms and the page rises back', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    expect(SheetDepth.progress.value, closeTo(1, 0.001));

    Navigator.of(tester.element(find.byKey(_sheetBody))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(SheetDepth.progress.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 141));
    expect(find.byKey(_sheetBody), findsNothing);
    expect(SheetDepth.progress.value, 0);
  });

  testWidgets('the page behind sinks by sheetBehindScale', (tester) async {
    await pumpApp(tester);
    final before = tester.getSize(find.byKey(_openButton));
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    final scale = tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(SheetDepthScaler),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .storage[0];
    expect(scale, closeTo(AuroraMotion.sheetBehindScale, 0.001));
    expect(before, isNotNull);
  });

  testWidgets('stacked sheets keep the page sunk until the last one closes', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    final first = tester.element(find.byKey(_sheetBody));
    unawaited(
      AuroraSheet.showAuto<void>(first, child: const SizedBox(height: 80)),
    );
    await tester.pumpAndSettle();
    expect(SheetDepth.progress.value, closeTo(1, 0.001));

    // Close the top one: the lower sheet is still open, the page stays sunk.
    Navigator.of(tester.element(find.byType(SizedBox).last)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(SheetDepth.progress.value, closeTo(1, 0.001));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.byKey(_sheetBody))).pop();
    await tester.pumpAndSettle();
    expect(SheetDepth.progress.value, 0);
  });

  testWidgets(
    'a sheet opened inside a tab navigator goes above it and sinks the page',
    (tester) async {
      final nestedKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        motionApp(
          SizedBox(
            width: 300,
            height: 300,
            child: Navigator(
              key: nestedKey,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Builder(
                  builder: (context) => TextButton(
                    key: _openButton,
                    onPressed: () => unawaited(
                      AuroraSheet.showAuto<void>(
                        context,
                        child: const SizedBox(key: _sheetBody, height: 120),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_openButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 210));
      final sheetContext = tester.element(find.byKey(_sheetBody));
      // The sheet lives on the root navigator, not the tab's nested one.
      expect(
        identical(
          Navigator.of(sheetContext),
          Navigator.of(sheetContext, rootNavigator: true),
        ),
        isTrue,
      );
      expect(nestedKey.currentState!.canPop(), isFalse);
      final route = ModalRoute.of(sheetContext)!;
      expect(route.animation!.value, closeTo(0.5, 0.05));
      expect(SheetDepth.progress.value, greaterThan(0));
      await tester.pumpAndSettle();
      expect(SheetDepth.progress.value, 1);
      // Closed from the opener's side with the root navigator: only the sheet
      // goes, and the tab's page stays.
      Navigator.of(
        tester.element(find.byKey(_openButton)),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();
      expect(find.byKey(_openButton), findsOneWidget);
      expect(find.byKey(_sheetBody), findsNothing);
      expect(SheetDepth.progress.value, 0);
    },
  );

  testWidgets('a route removed abruptly resets the depth to 0', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pump(); // first frame starts the ticker
    await tester.pump(const Duration(milliseconds: 100));
    expect(SheetDepth.progress.value, greaterThan(0));

    final route = ModalRoute.of(tester.element(find.byKey(_sheetBody)))!;
    final navigator = Navigator.of(tester.element(find.byKey(_sheetBody)));
    navigator.removeRoute(route);
    await tester.pump();
    await tester.pump();
    expect(SheetDepth.progress.value, 0);
  });

  testWidgets('the whole tree disposed mid-open leaves the depth at 0', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(SheetDepth.progress.value, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(SheetDepth.progress.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduce Motion: crossfade settled by 150 ms, no sink', (
    tester,
  ) async {
    await pumpApp(tester, reduceMotion: true);
    await tester.tap(find.byKey(_openButton));
    await tester.pump();
    await tester.pump(); // first frame starts the ticker
    await tester.pump(const Duration(milliseconds: 75));
    expect(SheetDepth.progress.value, 0);
    final fading = tester.widget<Opacity>(
      find
          .ancestor(of: find.byKey(_sheetBody), matching: find.byType(Opacity))
          .first,
    );
    expect(fading.opacity, inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 76));
    final route = ModalRoute.of(tester.element(find.byKey(_sheetBody)))!;
    expect(route.animation!.status, AnimationStatus.completed);
    expect(SheetDepth.progress.value, 0);
  });

  testWidgets('a drag tracks the finger and a fling closes the sheet', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    final restTop = sheetTop(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_sheetBody)),
    );
    await gesture.moveBy(const Offset(0, 20)); // the first 20 is touch slop
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    expect(sheetTop(tester) - restTop, closeTo(60, 4));
    // Depth follows the sheet while it is dragged.
    expect(SheetDepth.progress.value, lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byKey(_sheetBody), findsOneWidget); // short drag: snaps back
    expect(SheetDepth.progress.value, closeTo(1, 0.001));

    await tester.fling(find.byKey(_sheetBody), const Offset(0, 400), 2000);
    await tester.pumpAndSettle();
    expect(find.byKey(_sheetBody), findsNothing);
    expect(SheetDepth.progress.value, 0);
  });

  testWidgets('a released drag settles back open on the spring (O4)', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    final route =
        ModalRoute.of(tester.element(find.byKey(_sheetBody)))!
            as AuroraSheetRoute<void>;
    // ignore: invalid_use_of_protected_member
    expect(route.controller, isA<AuroraSheetController>());
    final restTop = sheetTop(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_sheetBody)),
    );
    await gesture.moveBy(const Offset(0, 20));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    final dragged = sheetTop(tester);
    expect(dragged, greaterThan(restTop));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Mid-settle: on its way back up, not yet home.
    expect(sheetTop(tester), lessThan(dragged));
    await tester.pumpAndSettle();
    expect(sheetTop(tester), closeTo(restTop, 0.5));
    expect(route.animation!.status, AnimationStatus.completed);
    expect(SheetDepth.progress.value, closeTo(1, 0.001));
  });

  testWidgets('actionSheet pops its value with the sheet context', (
    tester,
  ) async {
    int? picked;
    await pumpApp(
      tester,
      open: (c) async => picked = await AuroraSheet.actionSheet(
        c,
        title: 'Pick',
        actions: const [AuroraSheetAction(label: 'One')],
      ),
    );
    await tester.tap(find.byKey(_openButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(picked, 0);
    expect(SheetDepth.progress.value, 0);
  });

  group('ConfirmDialog', () {
    Future<void> openDialog(WidgetTester tester, {bool reduce = false}) async {
      await pumpApp(
        tester,
        reduceMotion: reduce,
        open: (c) => ConfirmDialog.show(
          c,
          title: 'Delete',
          message: 'Sure?',
          confirmLabel: 'Delete',
          onConfirm: () {},
        ),
      );
      await tester.tap(find.byKey(_openButton));
      await tester.pump();
      await tester.pump(); // first frame starts the ticker
    }

    double scaleOf(WidgetTester tester) => tester
        .widget<ScaleTransition>(
          find
              .ancestor(
                of: find.byType(Dialog),
                matching: find.byType(ScaleTransition),
              )
              .first,
        )
        .scale
        .value;

    testWidgets('starts at 0.94 scale and settles at 1 over 200 ms', (
      tester,
    ) async {
      await openDialog(tester);
      expect(scaleOf(tester), closeTo(AuroraMotion.dialogStartScale, 0.001));
      await tester.pump(AuroraMotion.dialog + const Duration(milliseconds: 1));
      expect(scaleOf(tester), closeTo(1, 0.001));
    });

    testWidgets('closes in 160 ms', (tester) async {
      await openDialog(tester);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(Dialog))).pop(false);
      await tester.pump();
      await tester.pump(); // first frame starts the ticker
      await tester.pump(const Duration(milliseconds: 161));
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('Reduce Motion: fade only, no scale', (tester) async {
      await openDialog(tester, reduce: true);
      expect(
        find.ancestor(
          of: find.byType(Dialog),
          matching: find.byType(ScaleTransition),
        ),
        findsNothing,
      );
      await tester.pump(AuroraMotion.fade + const Duration(milliseconds: 1));
      final route = ModalRoute.of(tester.element(find.byType(Dialog)))!;
      expect(route.animation!.status, AnimationStatus.completed);
    });
  });
}
