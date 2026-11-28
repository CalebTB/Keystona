import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_odometer.dart';
import 'package:keystona/features/documents/models/docs_expiry.dart';
import 'package:keystona/features/documents/widgets/detail/viewer_page_dots.dart';
import 'package:keystona/features/documents/widgets/detail/zoomable_page.dart';
import 'package:keystona/features/documents/widgets/expiring/expiry_countdown.dart';
import 'package:keystona/features/documents/widgets/peek/peek_overlay.dart';
import 'package:keystona/features/documents/widgets/peek/peekable.dart';

import '../detail_search/detail_search_support.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

DocsExpiry _expiry(int days) => DocsExpiry.of(daysFromNow(days));

void main() {
  setUp(ExpiryCountdownMemory.reset);

  group('C3 countdown', () {
    testWidgets('a count that moved since last seen rolls to the new number', (
      tester,
    ) async {
      ExpiryCountdownMemory.remember('d1', 10);
      await tester.pumpWidget(
        _app(ExpiryCountdownChip(docId: 'd1', expiry: _expiry(9))),
      );
      expect(
        tester.widget<AuroraOdometer>(find.byType(AuroraOdometer)).value,
        10,
      );
      await tester.pump();
      expect(
        tester.widget<AuroraOdometer>(find.byType(AuroraOdometer)).value,
        9,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('first show runs the count up from 0; words stay', (
      tester,
    ) async {
      int shown() =>
          tester.widget<AuroraOdometer>(find.byType(AuroraOdometer)).value;
      await tester.pumpWidget(
        _app(ExpiryCountdownChip(docId: 'd2', expiry: _expiry(8))),
      );
      expect(shown(), 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Mid-roll: the number has its target and the old digit is still
      // moving out (two glyph columns in the tree).
      expect(shown(), 8);
      expect(find.text('0'), findsWidgets);
      await tester.pumpAndSettle();
      expect(shown(), 8);
      expect(find.bySemanticsLabel('8 DAYS'), findsOneWidget);

      // A rebuild and a remount do not replay it.
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(
        _app(ExpiryCountdownChip(docId: 'd2', expiry: _expiry(8))),
      );
      expect(shown(), 8);
    });

    testWidgets('the roll waits for the reveal to finish', (tester) async {
      final fade = ValueNotifier<double>(0.2);
      int shown() =>
          tester.widget<AuroraOdometer>(find.byType(AuroraOdometer)).value;
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<double>(
            valueListenable: fade,
            builder: (_, v, child) => Opacity(opacity: v, child: child),
            child: ExpiryCountdownChip(docId: 'd6', expiry: _expiry(8)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(shown(), 0);
      fade.value = 1;
      await tester.pump();
      await tester.pump();
      expect(shown(), 8);
      await tester.pumpAndSettle();
    });

    testWidgets('Reduce Motion: the count is static from the first frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: ExpiryCountdownChip(docId: 'd7', expiry: _expiry(8)),
          ),
        ),
      );
      expect(
        tester.widget<AuroraOdometer>(find.byType(AuroraOdometer)).value,
        8,
      );
    });

    testWidgets('today and expired are plain words, not a roll', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(ExpiryCountdownChip(docId: 'd3', expiry: _expiry(-2))),
      );
      expect(find.byType(AuroraOdometer), findsNothing);
      expect(find.text('EXPIRED'), findsOneWidget);
    });

    testWidgets('the bell rings once per first appearance, not per rebuild', (
      tester,
    ) async {
      Widget bell() => _app(
        const ExpiryBell(
          docId: 'd4',
          ring: true,
          child: SizedBox.square(dimension: 40),
        ),
      );
      double sin(WidgetTester t) => t
          .widget<Transform>(
            find.descendant(
              of: find.byType(ExpiryBell),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[1];

      await tester.pumpWidget(bell());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(sin(tester), isNot(0));
      await tester.pumpAndSettle();
      expect(sin(tester), 0);

      // Remount: already rung this session, so it stays still.
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(bell());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(sin(tester), 0);
    });

    testWidgets('the bell waits until the page is revealed, then rings', (
      tester,
    ) async {
      final fade = ValueNotifier<double>(0.3);
      double sin(WidgetTester t) => t
          .widget<Transform>(
            find.descendant(
              of: find.byType(ExpiryBell),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[1];
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<double>(
            valueListenable: fade,
            builder: (_, v, child) => Opacity(opacity: v, child: child),
            child: const ExpiryBell(
              docId: 'd8',
              ring: true,
              child: SizedBox.square(dimension: 40),
            ),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        expect(sin(tester), 0, reason: 'still revealing');
      }
      fade.value = 1;
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(sin(tester), isNot(0));
      await tester.pumpAndSettle();
    });

    testWidgets('outside the reminder window it does not claim the ring', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ExpiryBell(
            docId: 'd5',
            ring: false,
            child: SizedBox.square(dimension: 40),
          ),
        ),
      );
      expect(ExpiryCountdownMemory.claimRing('d5'), isTrue);
    });
  });

  group('D4 viewer', () {
    testWidgets('the current dot is stretched; the others rest', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const ViewerPageDots(index: 1, count: 3)));
      await tester.pumpAndSettle();
      final dots = find.byType(AnimatedContainer);
      final w = [for (var i = 0; i < 3; i++) tester.getSize(dots.at(i)).width];
      expect(w[1], greaterThan(w[0]));
      expect(w[0], w[2]);
      expect(
        w[1] / w[0],
        closeTo(AuroraMotionDocs.dotLong / AuroraMotionDocs.dotSize, 0.01),
      );
      expect(find.text('2 of 3'), findsOneWidget);
    });

    testWidgets('double-tap zooms in, double-tap again springs to fit', (
      tester,
    ) async {
      final zoomed = <bool>[];
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            height: 300,
            child: ZoomablePage(
              onZoomed: zoomed.add,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      double scale() => tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      Future<void> doubleTap() async {
        final p =
            tester.getCenter(find.byType(ZoomablePage)) + const Offset(40, 20);
        await tester.tapAt(p);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(p);
        await tester.pumpAndSettle();
      }

      await doubleTap();
      expect(scale(), closeTo(AuroraMotionDocs.doubleTapZoom, 0.01));
      expect(zoomed, [true]);
      await doubleTap();
      expect(scale(), closeTo(1, 0.01));
      expect(zoomed, [true, false]);
    });
  });

  group('D3 peek', () {
    Widget row() => scopeWrap(
      detailOverrides(
        documents: DocumentsStore(
          fixtureDocument(mimeType: 'text/plain', pageCount: 4),
        ),
      ),
      _app(
        const Peekable(
          documentId: 'doc-1',
          title: 'Homeowners policy',
          child: SizedBox(
            width: 300,
            height: 64,
            child: ColoredBox(color: Colors.white),
          ),
        ),
      ),
    );

    testWidgets('hold opens one blur layer; letting go removes it', (
      tester,
    ) async {
      await tester.pumpWidget(row());
      final g = await tester.startGesture(
        tester.getCenter(find.byType(Peekable)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(AuroraMotionDocs.peekGrow);
      expect(find.byType(PeekOverlay), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('Homeowners policy'), findsOneWidget);
      expect(find.text('4 pages'), findsOneWidget);

      await g.up();
      await tester.pump();
      await tester.pump(
        AuroraMotionDocs.peekShrink + const Duration(milliseconds: 50),
      );
      expect(find.byType(PeekOverlay), findsNothing);
    });

    testWidgets('a quick tap never opens the peek', (tester) async {
      await tester.pumpWidget(row());
      await tester.tap(find.byType(Peekable));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(PeekOverlay), findsNothing);
    });

    testWidgets('backgrounding the app removes the preview at once (S5)', (
      tester,
    ) async {
      await tester.pumpWidget(row());
      final g = await tester.startGesture(
        tester.getCenter(find.byType(Peekable)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(AuroraMotionDocs.peekGrow);
      expect(find.byType(PeekOverlay), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byType(PeekOverlay), findsNothing);
      await g.up();
      await tester.pump();
    });

    testWidgets('holding on pops to the full viewer', (tester) async {
      await tester.pumpWidget(row());
      final g = await tester.startGesture(
        tester.getCenter(find.byType(Peekable)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(AuroraMotionDocs.peekGrow + AuroraMotionDocs.peekHold);
      await tester.pump(
        AuroraMotionDocs.peekPop + const Duration(milliseconds: 50),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Preview not available'), findsOneWidget);
      expect(find.byType(PeekOverlay), findsNothing);
      await g.up();
      await tester.pump();
    });
  });
}
