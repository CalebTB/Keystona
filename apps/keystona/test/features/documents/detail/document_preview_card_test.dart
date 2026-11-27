import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/documents/providers/document_repositories_provider.dart';
import 'package:keystona/features/documents/repositories/document_files_repository.dart';
import 'package:keystona/features/documents/services/pdf_first_page.dart';
import 'package:keystona/features/documents/widgets/detail/document_first_page.dart';
import 'package:keystona/features/documents/widgets/detail/document_preview_card.dart';

import '../detail_search/detail_search_support.dart';

class _Files implements DocumentFilesRepository {
  _Files({this.fail = false});

  final bool fail;
  final List<String> signed = [];

  @override
  Future<String?> signedUrl(String path) async {
    signed.add(path);
    if (fail) throw Exception('offline');
    return 'https://files.test/$path';
  }

  @override
  Future<Uint8List> download(String path) async {
    if (fail) throw Exception('offline');
    return Uint8List.fromList([1, 2, 3]);
  }
}

Widget _card(dynamic doc, DocumentFilesRepository files) => ProviderScope(
  overrides: [documentFilesRepositoryProvider.overrideWithValue(files)],
  child: MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 340,
          child: DocumentPreviewCard(document: doc, onOpen: () {}),
        ),
      ),
    ),
  ),
);

/// A valid 1x1 PNG.
final Uint8List _png = Uint8List.fromList(const [
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  13,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  248,
  255,
  255,
  63,
  0,
  5,
  254,
  2,
  254,
  167,
  53,
  129,
  132,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
]);

void main() {
  tearDown(() => PdfFirstPage.override = null);

  testWidgets('no thumbnail, an image: the photo itself, keyed by its path', (
    tester,
  ) async {
    final files = _Files();
    final doc = fixtureDocument(
      mimeType: 'image/jpeg',
    ).copyWith(filePath: 'u-1/p-1/paint-receipt.jpg');
    await tester.pumpWidget(_card(doc, files));
    await tester.pump();
    await tester.pump();

    expect(files.signed, ['u-1/p-1/paint-receipt.jpg']);
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageUrl, 'https://files.test/u-1/p-1/paint-receipt.jpg');
    expect(image.cacheKey, 'u-1/p-1/paint-receipt.jpg');
    expect(image.memCacheWidth, isNotNull);
  });

  testWidgets('no thumbnail, a PDF: page 1 from the shared renderer', (
    tester,
  ) async {
    double? asked;
    PdfFirstPage.override = (data, pixelWidth) async {
      asked = pixelWidth;
      return _png;
    };
    await tester.pumpWidget(_card(fixtureDocument(), _Files()));
    await tester.pump();
    await tester.pump();

    expect(asked, isNotNull);
    expect(asked, greaterThan(0));
    expect(
      find.descendant(
        of: find.byType(DocumentFirstPage),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a file that cannot load leaves the placeholder page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(fixtureDocument(mimeType: 'image/png'), _Files(fail: true)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byType(DocumentFirstPage), findsOneWidget);
    expect(find.byType(ExcludeSemantics), findsWidgets);

    PdfFirstPage.override = (_, _) async => throw Exception('bad pdf');
    await tester.pumpWidget(_card(fixtureDocument(), _Files()));
    await tester.pump();
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('while the file loads the placeholder page shows, not a blank', (
    tester,
  ) async {
    await tester.pumpWidget(_card(fixtureDocument(), _Files()));
    expect(find.byType(DocumentFirstPage), findsOneWidget);
    expect(find.byType(ExcludeSemantics), findsWidgets);
  });

  testWidgets('a stored thumbnail is used, and the file is not fetched', (
    tester,
  ) async {
    final files = _Files();
    final doc = fixtureDocument().copyWith(thumbnailPath: 'u-1/p-1/thumb.jpg');
    await tester.pumpWidget(_card(doc, files));
    await tester.pump();
    await tester.pump();
    expect(files.signed, ['u-1/p-1/thumb.jpg']);
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.cacheKey, 'u-1/p-1/thumb.jpg');
    expect(find.byType(DocumentFirstPage), findsNothing);
  });
}
