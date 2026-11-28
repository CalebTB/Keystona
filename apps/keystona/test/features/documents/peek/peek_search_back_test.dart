import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/documents/providers/document_repositories_provider.dart';
import 'package:keystona/features/documents/screens/document_search_screen.dart';
import 'package:keystona/features/documents/widgets/detail/document_file_viewer.dart';
import 'package:keystona/features/documents/widgets/peek/peekable.dart';

import '../detail_search/detail_search_support.dart';

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

/// Holds the first [Peekable] until it pops open into the viewer.
Future<void> _peekIntoViewer(WidgetTester tester) async {
  final g = await tester.startGesture(tester.getCenter(find.byType(Peekable)));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(AuroraMotionDocs.peekGrow + AuroraMotionDocs.peekHold);
  await tester.pump(
    AuroraMotionDocs.peekPop + const Duration(milliseconds: 50),
  );
  await tester.pump();
  await tester.pump();
  expect(find.byType(DocumentFileViewer), findsOneWidget);
  await g.up();
  await tester.pump();
}

/// The clip the viewer is drawn in while Back shrinks it.
Rect _viewerClip(WidgetTester tester) => tester.getRect(
  find
      .ancestor(
        of: find.byType(DocumentFileViewer),
        matching: find.byType(ClipRRect),
      )
      .first,
);

void main() {
  testWidgets('D3: Back from a peek on a search result shrinks into its row', (
    tester,
  ) async {
    final store = DocumentsStore(
      fixtureDocument(mimeType: 'text/plain').copyWith(name: 'Dryer manual'),
    );
    final repo = FakeSearchRepository(hits: [hit('doc-1', 'Dryer manual')]);
    await openScreen(tester, const DocumentSearchScreen(), [
      documentSearchRepositoryProvider.overrideWithValue(repo),
      ...detailOverrides(documents: store),
    ]);
    await tester.enterText(find.byType(TextField), 'manual');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));
    await _peekIntoViewer(tester);

    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotionDocs.peekShrink ~/ 2);
    final clip = _viewerClip(tester);
    // Mid-shrink the page has left the screen edges for the row.
    expect(clip.top, greaterThan(0));
    expect(clip.left, greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('D3: a list that rebuilds under the viewer still gets the '
      'shrink, into the row that replaced the old one', (tester) async {
    final store = DocumentsStore(fixtureDocument(mimeType: 'text/plain'));
    var generation = 0;
    late StateSetter rebuild;
    await tester.pumpWidget(
      scopeWrap(
        detailOverrides(documents: store),
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                // A new key = a new element and state for the same document,
                // like search results re-running behind the viewer.
                return Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 24, top: 120),
                    child: KeyedSubtree(
                      key: ValueKey(generation),
                      child: const Peekable(
                        documentId: 'doc-1',
                        title: 'Homeowners policy',
                        child: SizedBox(
                          width: 300,
                          height: 64,
                          child: ColoredBox(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await _peekIntoViewer(tester);

    rebuild(() => generation++);
    await tester.pump();

    _navigator(tester).pop();
    await tester.pump();
    await tester.pump(AuroraMotionDocs.peekShrink ~/ 2);
    final clip = _viewerClip(tester);
    expect(clip.top, greaterThan(0));
    expect(clip.left, greaterThan(0));
    await tester.pumpAndSettle();
  });
}
