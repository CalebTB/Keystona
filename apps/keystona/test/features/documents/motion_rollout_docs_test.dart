import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/documents/providers/document_repositories_provider.dart';
import 'package:keystona/features/documents/screens/document_detail_screen.dart';
import 'package:keystona/features/documents/screens/document_search_screen.dart';
import 'package:keystona/features/documents/screens/document_upload_screen.dart';
import 'package:keystona/features/documents/screens/documents_expiring_screen.dart';
import 'package:keystona/features/documents/widgets/document_detail_skeleton.dart';
import 'package:keystona/features/documents/widgets/expiring/expiring_skeleton.dart';
import 'package:keystona/features/documents/widgets/search/search_skeleton.dart';
import 'package:keystona/features/documents/widgets/upload/upload_form_skeleton.dart';

import 'detail_search/detail_search_support.dart';
import 'upload/upload_test_support.dart' hide kCounts;

/// Rollout track 4: C10 (skeleton to content reveal) and C9 (re-sort) on the
/// Docs screens.
void main() {
  group('C10 skeleton to reveal', () {
    testWidgets('expiring: skeleton, then it fades over the revealed list', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = FakeExpiringRepository([
        expiring('a', 'Bath renovation permit', 20),
      ], gate: gate);
      await openScreen(tester, const DocumentsExpiringScreen(), [
        expiringDocumentsRepositoryProvider.overrideWithValue(repo),
      ]);
      expect(find.byType(ExpiringSkeleton), findsOneWidget);
      expect(find.text('Bath renovation permit'), findsNothing);

      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Content is in, the skeleton is still on top and fading.
      expect(find.text('Bath renovation permit'), findsOneWidget);
      expect(find.byType(ExpiringSkeleton), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(ExpiringSkeleton), findsNothing);
      expect(find.text('Bath renovation permit'), findsOneWidget);
    });

    testWidgets('expiring: a refresh with data at rest never replays it', (
      tester,
    ) async {
      final repo = FakeExpiringRepository([
        expiring('a', 'Bath renovation permit', 20),
      ]);
      await openScreen(tester, const DocumentsExpiringScreen(), [
        expiringDocumentsRepositoryProvider.overrideWithValue(repo),
      ]);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ExpiringSkeleton), findsNothing);
      expect(find.text('Bath renovation permit'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('detail: skeleton, then the reveal', (tester) async {
      final gate = Completer<void>();
      final store = DocumentsStore(fixtureDocument(), gate: gate);
      await openScreen(
        tester,
        const DocumentDetailScreen(documentId: 'doc-1'),
        detailOverrides(documents: store),
      );
      expect(find.byType(DocumentDetailSkeleton), findsOneWidget);
      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(DocumentDetailSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentDetailSkeleton), findsNothing);
      expect(find.text(fixtureDocument().name), findsWidgets);
    });

    testWidgets('search start: skeleton, then the reveal', (tester) async {
      final gate = Completer<Map<String, int>>();
      await openScreen(
        tester,
        const DocumentSearchScreen(),
        searchOverrides(
          repository: FakeSearchRepository(),
          counts: (ref) => gate.future,
        ),
      );
      expect(find.byType(SearchSkeleton), findsOneWidget);
      gate.complete(kCounts);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SearchSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(SearchSkeleton), findsNothing);
    });

    testWidgets('upload form: skeleton while categories load, then reveal', (
      tester,
    ) async {
      final gate = Completer<void>();
      await openScreen(
        tester,
        const DocumentUploadScreen(),
        uploadOverrides(categoriesGate: gate),
      );
      expect(find.byType(UploadFormSkeleton), findsOneWidget);
      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(UploadFormSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(UploadFormSkeleton), findsNothing);
      expect(find.text('FILE'), findsOneWidget);
    });
  });

  group('C9 expiring re-sort', () {
    testWidgets('a range tab moves the bands; the 30 day band stays on top', (
      tester,
    ) async {
      final repo = FakeExpiringRepository([
        expiring('a', 'Insurance', 8),
        expiring('b', 'Washer warranty', 65),
        expiring('c', 'Termite bond', 117),
      ]);
      await openScreen(tester, const DocumentsExpiringScreen(), [
        expiringDocumentsRepositoryProvider.overrideWithValue(repo),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('NEXT 90 DAYS').hitTestable(), findsOneWidget);
      final top30 = tester.getTopLeft(find.text('NEXT 30 DAYS')).dy;

      await tester.tap(find.text('30 days'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // Mid-move the hidden band is still painted (it fades), not cut.
      expect(find.text('Washer warranty'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('NEXT 90 DAYS').hitTestable(), findsNothing);
      expect(tester.getTopLeft(find.text('NEXT 30 DAYS')).dy, top30);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('LATER').hitTestable(), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('LATER')).dy,
        greaterThan(tester.getTopLeft(find.text('NEXT 90 DAYS')).dy),
      );
    });
  });
}
