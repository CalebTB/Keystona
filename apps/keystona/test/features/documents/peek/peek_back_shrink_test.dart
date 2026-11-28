import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/documents/widgets/detail/document_file_viewer.dart';

import '../detail_search/detail_search_support.dart';

const Key _row = Key('row');
const Key _open = Key('open');

/// A list row and a button that opens the viewer the way the peek does.
Widget _app({
  bool reduceMotion = false,
  Rect? Function()? rowRect,
  bool instant = true,
}) {
  final doc = fixtureDocument(mimeType: 'text/plain');
  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Scaffold(
        body: Column(
          children: [
            const SizedBox(height: 120),
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: const SizedBox(
                key: _row,
                width: 300,
                height: 64,
                child: ColoredBox(color: Colors.white),
              ),
            ),
            TextButton(
              key: _open,
              onPressed: () => DocumentFileViewer.open(
                context,
                doc,
                instant: instant,
                rowRect: rowRect ?? () => null,
              ),
              child: const Text('open'),
            ),
          ],
        ),
      ),
    ),
  );
}

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

Rect _viewerRect(WidgetTester tester) => tester.getRect(
  find
      .ancestor(
        of: find.text('Preview not available'),
        matching: find.byType(ClipRRect),
      )
      .first,
);

void main() {
  testWidgets('forward is instant: the viewer is up on the next frame', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_open));
    await tester.pump();
    await tester.pump();
    expect(find.text('Preview not available'), findsOneWidget);
  });

  testWidgets('Back shrinks the viewer into the row it came from', (
    tester,
  ) async {
    late Rect row;
    await tester.pumpWidget(_app(rowRect: () => row));
    row = tester.getRect(find.byKey(_row));
    await tester.tap(find.byKey(_open));
    await tester.pump();
    await tester.pump();

    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotionDocs.peekShrink ~/ 2);
    final mid = _viewerRect(tester);
    expect(mid.width, lessThan(tester.view.physicalSize.width / 3));
    expect(mid.width, greaterThan(row.width * 0.99));
    expect(mid.top, allOf(greaterThan(0), lessThan(row.top)));

    await tester.pump(
      AuroraMotionDocs.peekShrink ~/ 2 - const Duration(milliseconds: 16),
    );
    final end = _viewerRect(tester);
    expect(end.left, closeTo(row.left, 6));
    expect(end.top, closeTo(row.top, 6));
    expect(end.width, closeTo(row.width, 6));
    expect(end.height, closeTo(row.height, 6));

    await tester.pumpAndSettle();
    expect(find.text('Preview not available'), findsNothing);
  });

  testWidgets('the row measured at Back wins over where it was at open', (
    tester,
  ) async {
    var row = const Rect.fromLTWH(10, 200, 200, 50);
    await tester.pumpWidget(_app(rowRect: () => row));
    await tester.tap(find.byKey(_open));
    await tester.pump();
    row = const Rect.fromLTWH(30, 300, 240, 60);
    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(
      AuroraMotionDocs.peekShrink - const Duration(milliseconds: 16),
    );
    final end = _viewerRect(tester);
    expect(end.top, closeTo(300, 8));
    expect(end.left, closeTo(30, 8));
    await tester.pumpAndSettle();
  });

  testWidgets('a row that is gone fades instead of shrinking', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byKey(_open));
    await tester.pump();
    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotionDocs.peekShrink ~/ 2);
    expect(find.byType(FadeTransition), findsWidgets);
    final size = tester.getSize(find.text('Preview not available'));
    expect(size.width, greaterThan(0));
    final scaffold = tester.getRect(find.byType(Scaffold).last);
    expect(
      scaffold.width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('a row that is only measurable a frame later still shrinks', (
    tester,
  ) async {
    var calls = 0;
    const row = Rect.fromLTWH(24, 120, 300, 64);
    await tester.pumpWidget(_app(rowRect: () => ++calls < 2 ? null : row));
    await tester.tap(find.byKey(_open));
    await tester.pump();
    await tester.pump();

    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotionDocs.peekShrink ~/ 2);
    expect(calls, 2);
    expect(_viewerRect(tester).top, greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('Reduce Motion fades in 150 ms, never shrinks', (tester) async {
    await tester.pumpWidget(
      _app(
        reduceMotion: true,
        rowRect: () => const Rect.fromLTWH(24, 120, 300, 64),
      ),
    );
    await tester.tap(find.byKey(_open));
    await tester.pump();
    await tester.pump();
    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotion.fade ~/ 2);
    expect(
      find.ancestor(
        of: find.text('Preview not available'),
        matching: find.byType(ClipRRect),
      ),
      findsNothing,
    );
    await tester.pump(AuroraMotion.fade);
    expect(find.text('Preview not available'), findsNothing);
  });

  testWidgets('the detail-screen open (not instant) is the ordinary route', (
    tester,
  ) async {
    await tester.pumpWidget(_app(instant: false));
    await tester.tap(find.byKey(_open));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Preview not available'), findsOneWidget);
    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.ancestor(
        of: find.text('Preview not available'),
        matching: find.byType(ClipRRect),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
  });
}
