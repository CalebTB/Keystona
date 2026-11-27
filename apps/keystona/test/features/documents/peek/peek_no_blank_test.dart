import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/theme/aurora_shadows.dart';
import 'package:keystona/core/widgets/loading_skeleton_card.dart';
import 'package:keystona/features/documents/widgets/peek/peek_overlay.dart';
import 'package:keystona/features/documents/widgets/peek/peek_preview_page.dart';
import 'package:keystona/features/documents/widgets/peek/peekable.dart';

import '../detail_search/detail_search_support.dart';

Widget _row(DocumentsStore store) => scopeWrap(
  detailOverrides(documents: store),
  MaterialApp(
    home: Scaffold(
      body: Center(
        child: Peekable(
          documentId: 'doc-1',
          title: 'Homeowners policy',
          child: const SizedBox(
            width: 300,
            height: 64,
            child: ColoredBox(color: Colors.white),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('D3: while the document loads the card shows a page, not blank '
      'white, and it has the modal shadow', (tester) async {
    final gate = Completer<void>();
    final store = DocumentsStore(
      fixtureDocument(mimeType: 'text/plain'),
      gate: gate,
    );
    await tester.pumpWidget(_row(store));
    final g = await tester.startGesture(
      tester.getCenter(find.byType(Peekable)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(AuroraMotionDocs.peekGrow);

    expect(find.byType(PeekOverlay), findsOneWidget);
    expect(find.byType(PeekPreviewPage), findsNothing);
    expect(find.byType(PeekPlaceholderPage), findsOneWidget);
    expect(find.byType(LoadingSkeletonCard), findsWidgets);

    final shadowed = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((d) {
          final dec = d.decoration;
          return dec is BoxDecoration && dec.boxShadow == AuroraShadows.modal;
        });
    expect(shadowed, isNotEmpty);

    // The document arrives: the real preview takes over, and the placeholder
    // stays underneath it, so the card is never blank in between.
    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(PeekPreviewPage), findsOneWidget);
    expect(find.byType(PeekPlaceholderPage), findsOneWidget);

    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('an image document shows the photo itself in the peek', (
    tester,
  ) async {
    final store = DocumentsStore(
      fixtureDocument(
        mimeType: 'image/jpeg',
      ).copyWith(filePath: 'u-1/p-1/paint-receipt.jpg'),
    );
    await tester.pumpWidget(_row(store));
    final g = await tester.startGesture(
      tester.getCenter(find.byType(Peekable)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(AuroraMotionDocs.peekGrow);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.cacheKey, 'u-1/p-1/paint-receipt.jpg');
    expect(find.byType(PeekPlaceholderPage), findsOneWidget);

    await g.up();
    await tester.pumpAndSettle();
  });
}
