import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_errors.dart';
import 'package:keystona/features/report/providers/report_providers.dart';
import 'package:keystona/features/report/providers/report_services_provider.dart';
import 'package:keystona/features/report/providers/report_share_controller.dart';
import 'package:keystona/features/report/providers/report_share_state.dart';
import 'package:keystona/features/report/report_share_copy.dart';
import 'package:keystona/features/report/screens/report_preview_screen.dart';
import 'package:keystona/features/report/services/report_photo_loader.dart';
import 'package:keystona/features/report/services/report_presets.dart';
import 'package:keystona/features/report/widgets/preview/report_preview_skeleton.dart';
import 'package:keystona/features/report/widgets/share/report_share_body.dart';

import '../../support/fake_report_repository.dart';
import '../../support/fake_report_services.dart';
import '../../support/report_fixtures.dart';
import '../../support/responsive_harness.dart';

const _pid = ReportFixtures.propertyId;

class _Rig {
  _Rig({FakeReportRepository? repo, FakeReportRenderer? renderer})
    : repo = repo ?? FakeReportRepository(),
      renderer = renderer ?? FakeReportRenderer(),
      sharer = FakeReportSharer(),
      store = MemoryRefreshStore();

  final FakeReportRepository repo;
  final FakeReportRenderer renderer;
  final FakeReportSharer sharer;
  final MemoryRefreshStore store;

  List<Override> get overrides => [
    reportRepositoryProvider.overrideWithValue(repo),
    reportRendererProvider.overrideWithValue(renderer),
    reportSharerProvider.overrideWithValue(sharer),
    reportRefreshStoreProvider.overrideWithValue(store),
    reportPhotoLoaderProvider.overrideWithValue(
      ReportPhotoLoader(source: FakeFileSource(), userId: null),
    ),
  ];

  Widget wrap(Widget app) => ProviderScope(
    // The app never retries a failed load (main.dart); nor do these tests.
    retry: noAutomaticRetry,
    overrides: overrides,
    child: app,
  );
}

ReportConfig get _sell => ReportPresets.forPurpose(ReportPurpose.sell);

void main() {
  group('Preview screen', () {
    testResponsive(
      'renders without overflow',
      () => ReportPreviewScreen(config: _sell, propertyId: _pid),
      wrap: (app) => _Rig().wrap(app),
    );

    testWidgets('skeleton while the PDF is being made', (tester) async {
      final rig = _Rig();
      rig.renderer.gate = Completer<void>();
      await pumpScreen(
        tester,
        () => ReportPreviewScreen(config: _sell, propertyId: _pid),
        viewport: kViewports[1],
        wrap: rig.wrap,
      );
      await tester.pump();
      expect(find.byType(ReportPreviewSkeleton), findsOneWidget);
      expect(find.text(ReportShareCopy.shareReport), findsOneWidget);
    });

    testWidgets('error shows Try again and retries', (tester) async {
      final rig = _Rig(repo: FakeReportRepository()..failWith = Exception('x'));
      await pumpScreen(
        tester,
        () => ReportPreviewScreen(config: _sell, propertyId: _pid),
        viewport: kViewports[1],
        wrap: rig.wrap,
      );
      await tester.pumpAndSettle();
      expect(find.text(ReportShareCopy.previewErrorTitle), findsOneWidget);
      rig.repo.failWith = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(ReportShareCopy.previewErrorTitle), findsNothing);
    });

    testWidgets('positions: Edit top left, Change + Share bottom', (
      tester,
    ) async {
      final rig = _Rig();
      await pumpScreen(
        tester,
        () => ReportPreviewScreen(config: _sell, propertyId: _pid),
        viewport: kViewports[1],
        wrap: rig.wrap,
      );
      await tester.pumpAndSettle();
      final size = tester.view.physicalSize;
      final edit = tester.getCenter(find.text(ReportShareCopy.edit));
      expect(edit.dx, lessThan(size.width / 4));
      expect(edit.dy, lessThan(size.height / 8));
      final change = tester.getCenter(find.text(ReportShareCopy.change));
      final share = tester.getCenter(find.text(ReportShareCopy.shareReport));
      expect(change.dy, greaterThan(size.height * 0.8));
      expect(share.dy, change.dy);
      expect(change.dx, lessThan(share.dx));
      expect(find.text('FOR BUYERS · 3 PAGES'), findsOneWidget);
    });
  });

  group('Share sheet', () {
    Future<void> open(
      WidgetTester tester,
      _Rig rig, {
      ReportConfig? config,
      TestViewport? viewport,
    }) async {
      await pumpScreen(
        tester,
        () => Scaffold(
          body: ReportShareBody(propertyId: _pid, config: config ?? _sell),
        ),
        viewport: viewport ?? kViewports[1],
        wrap: rig.wrap,
      );
      await tester.pumpAndSettle();
    }

    testResponsive(
      'renders without overflow',
      () => Scaffold(
        body: ReportShareBody(propertyId: _pid, config: _sell),
      ),
      wrap: (app) =>
          _Rig(repo: FakeReportRepository(active: liveRowWithPdf())).wrap(app),
    );

    testWidgets('three options; the CTA follows the chosen one', (
      tester,
    ) async {
      await open(tester, _Rig());
      expect(find.text(ReportShareCopy.wayLinkTitle), findsOneWidget);
      expect(find.text(ReportShareCopy.wayPdfTitle), findsOneWidget);
      expect(find.text(ReportShareCopy.wayQrTitle), findsOneWidget);
      expect(find.text(ReportShareCopy.ctaLink), findsOneWidget);
      await tester.tap(find.text(ReportShareCopy.wayPdfTitle));
      await tester.pumpAndSettle();
      expect(find.text(ReportShareCopy.ctaPdf), findsOneWidget);
      await tester.tap(find.text(ReportShareCopy.wayQrTitle));
      await tester.pumpAndSettle();
      expect(find.text(ReportShareCopy.ctaQr), findsOneWidget);
    });

    testWidgets('Emergency on: link and QR are disabled, PDF is chosen', (
      tester,
    ) async {
      final me = ReportPresets.forPurpose(ReportPurpose.me);
      await open(tester, _Rig(), config: me);
      expect(find.text(ReportShareCopy.emergencyNoLink), findsOneWidget);
      expect(find.text(ReportShareCopy.ctaPdf), findsOneWidget);
      await tester.tap(find.text(ReportShareCopy.wayLinkTitle));
      await tester.pumpAndSettle();
      expect(find.text(ReportShareCopy.ctaPdf), findsOneWidget);
      expect(find.text(ReportShareCopy.ctaLink), findsNothing);
    });

    testWidgets('Turn off sits at the right edge of the link card', (
      tester,
    ) async {
      await open(
        tester,
        _Rig(repo: FakeReportRepository(active: liveRowWithPdf())),
      );
      final size = tester.view.physicalSize;
      final off = tester.getTopRight(find.text(ReportShareCopy.turnOff));
      expect(off.dx, greaterThan(size.width * 0.75));
      final copy = tester.getTopRight(find.text(ReportShareCopy.copy));
      expect(copy.dx, greaterThan(size.width * 0.75));
      expect(
        find.text('Opened 3 times · last opened', skipOffstage: false),
        findsNothing,
      );
      expect(find.textContaining('Opened 3 times'), findsOneWidget);
    });

    testWidgets('Copy & share link publishes then shares the link', (
      tester,
    ) async {
      final rig = _Rig();
      await open(tester, rig);
      await tester.tap(find.text(ReportShareCopy.ctaLink));
      await tester.pumpAndSettle();
      expect(rig.repo.publishes, hasLength(1));
      expect(rig.repo.attaches, hasLength(1));
      expect(
        rig.sharer.links.single.toString(),
        endsWith(ReportFixtures.token),
      );
    });

    testWidgets('Share PDF sends the same bytes the preview made', (
      tester,
    ) async {
      final rig = _Rig();
      await open(tester, rig);
      await tester.tap(find.text(ReportShareCopy.wayPdfTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ReportShareCopy.ctaPdf));
      await tester.pumpAndSettle();
      expect(
        rig.sharer.files.single.name,
        '1428-Elm-Hollow-Ln-Home-History.pdf',
      );
      expect(rig.sharer.files.single.mime, 'application/pdf');
      expect(rig.sharer.files.single.bytes, 1200000);
      expect(rig.repo.publishes, isEmpty, reason: 'a file needs no link');
    });
  });

  group('Share controller: Turn off', () {
    ProviderContainer container(_Rig rig) {
      final c = ProviderContainer(overrides: rig.overrides);
      addTearDown(c.dispose);
      return c;
    }

    test('optimistic, and the link row is gone afterwards', () async {
      final rig = _Rig(repo: FakeReportRepository(active: liveRowWithPdf()));
      final c = container(rig);
      final p = reportShareControllerProvider(_pid, _sell);
      await c.read(p.future);
      final future = c.read(p.notifier).turnOff();
      expect(c.read(p).value!.report, isNull, reason: 'optimistic');
      await future;
      expect(rig.repo.revokes, [ReportFixtures.reportId]);
    });

    test('a failure rolls the link back and rethrows', () async {
      final rig = _Rig(repo: FakeReportRepository(active: liveRowWithPdf()));
      final c = container(rig);
      final p = reportShareControllerProvider(_pid, _sell);
      await c.read(p.future);
      rig.repo.failWith = const ReportNotFoundException();
      await expectLater(
        c.read(p.notifier).turnOff(),
        throwsA(isA<ReportNotFoundException>()),
      );
      expect(c.read(p).value!.report, isNotNull);
      expect(c.read(p).value!.report!.id, ReportFixtures.reportId);
    });

    test(
      'mode change on a live link rolls back when the server refuses',
      () async {
        final rig = _Rig(repo: FakeReportRepository(active: liveRowWithPdf()));
        final c = container(rig);
        final p = reportShareControllerProvider(_pid, _sell);
        await c.read(p.future);
        rig.repo.failWith = const ReportInvalidException('invalid_mode');
        await expectLater(
          c.read(p.notifier).setMode(ReportMode.frozen),
          throwsA(isA<ReportInvalidException>()),
        );
        expect(c.read(p).value!.mode, ReportMode.live);
      },
    );

    test(
      'Emergency config starts on the PDF way and ignores link/QR',
      () async {
        final rig = _Rig();
        final c = container(rig);
        final me = ReportPresets.forPurpose(ReportPurpose.me);
        final p = reportShareControllerProvider(_pid, me);
        await c.read(p.future);
        expect(c.read(p).value!.way, ShareWay.pdf);
        c.read(p.notifier).selectWay(ShareWay.link);
        expect(c.read(p).value!.way, ShareWay.pdf);
      },
    );

    test('state is gone after the sheet closes (autoDispose)', () async {
      final rig = _Rig(repo: FakeReportRepository(active: liveRowWithPdf()));
      final c = container(rig);
      final p = reportShareControllerProvider(_pid, _sell);
      final sub = c.listen(p, (_, _) {});
      await c.read(p.future);
      await c.read(p.notifier).setMode(ReportMode.frozen);
      sub.close();
      await Future<void>.delayed(Duration.zero);
      rig.repo.active = null;
      final again = await c.read(p.future);
      expect(again.report, isNull);
      expect(again.mode, ReportMode.live);
    });
  });
}
