import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/router/shell/docs_fly_controller.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/documents/models/document_scan.dart';
import 'package:keystona/features/documents/providers/document_upload_provider.dart';
import 'package:keystona/features/documents/screens/document_upload_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'upload_test_support.dart';

/// C4: the page flies into the Docs tab only after a scanned document was
/// really saved (S1). The shell plays it; this is the trigger.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ScannedFile.reset();
  });
  tearDown(ScannedFile.reset);

  final scanFile = File('/nonexistent/scan.jpg');
  final preview = File('/nonexistent/scan_preview.jpg');

  ProviderContainer container(FakeUploadRepository repo, {required bool scan}) {
    final c = ProviderContainer(overrides: uploadOverrides(repo: repo));
    addTearDown(c.dispose);
    final notifier = c.read(documentUploadProvider.notifier);
    if (scan) {
      final outcome = ScanOutcome(
        file: scanFile,
        mimeType: 'image/jpeg',
        sizeBytes: 1024,
        pageCount: 1,
        previewFile: preview,
        smart: false,
      );
      notifier.setScan(outcome, label: outcome.label);
      notifier.setName('Receipt');
      ScannedFile.mark(scanFile);
    } else {
      notifier.setPickedFile(
        file: File('/nonexistent/furnace.pdf'),
        mimeType: 'application/pdf',
        sizeBytes: 1024,
        name: 'furnace',
      );
    }
    return c;
  }

  Future<void> save(WidgetTester tester, ProviderContainer c) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = routerFor(const DocumentUploadScreen());
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('HOME'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SaveButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a saved scan flies its first page into the Docs tab', (
    tester,
  ) async {
    final repo = FakeUploadRepository();
    final c = container(repo, scan: true);
    final fly = c.read(shellDocsFlyProvider);
    await save(tester, c);
    expect(repo.calls, 1);
    expect(fly.flyToken, 1);
    expect(fly.snapshot, preview);
  });

  testWidgets('a failed save shows nothing', (tester) async {
    final repo = FakeUploadRepository()..error = Exception('storage 500');
    final c = container(repo, scan: true);
    final fly = c.read(shellDocsFlyProvider);
    await save(tester, c);
    expect(repo.calls, 1);
    expect(fly.flyToken, 0);
    expect(fly.badge, 0);
  });

  testWidgets('a retry that lands flies once', (tester) async {
    final repo = FakeUploadRepository()..error = Exception('storage 500');
    final c = container(repo, scan: true);
    final fly = c.read(shellDocsFlyProvider);
    await save(tester, c);
    expect(fly.flyToken, 0);
    repo.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(fly.flyToken, 1);
  });

  testWidgets('a file picked from the library or Files never flies', (
    tester,
  ) async {
    final repo = FakeUploadRepository();
    final c = container(repo, scan: false);
    final fly = c.read(shellDocsFlyProvider);
    await save(tester, c);
    expect(repo.calls, 1);
    expect(fly.flyToken, 0);
  });

  testWidgets('a scan mark left by an abandoned flow does not fly a later '
      'file', (tester) async {
    ScannedFile.mark(scanFile);
    final repo = FakeUploadRepository();
    final c = container(repo, scan: false);
    ScannedFile.mark(scanFile);
    final fly = c.read(shellDocsFlyProvider);
    await save(tester, c);
    expect(fly.flyToken, 0);
  });
}
