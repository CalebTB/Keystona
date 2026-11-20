import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_errors.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/report_fingerprint.dart';
import 'package:keystona/features/report/services/report_photo_loader.dart';
import 'package:keystona/features/report/services/report_presets.dart';
import 'package:keystona/features/report/services/report_publisher.dart';
import 'package:keystona/features/report/services/report_refresh_store.dart';
import 'package:keystona/features/report/services/report_refresher.dart';
import 'package:keystona/features/report/services/report_zip.dart';

import '../../support/fake_report_repository.dart';
import '../../support/fake_report_services.dart';
import '../../support/report_fixtures.dart';

ReportPublisher _publisher(
  FakeReportRepository repo,
  FakeReportRenderer renderer,
  MemoryRefreshStore store, {
  DateTime? now,
}) => ReportPublisher(
  repository: repo,
  renderer: renderer,
  photos: ReportPhotoLoader(source: FakeFileSource(), userId: null),
  store: store,
  now: now == null ? null : () => now,
);

void main() {
  final config = ReportPresets.forPurpose(ReportPurpose.sell);
  const pid = ReportFixtures.propertyId;

  group('ReportPublisher', () {
    test('publish -> render -> attach with the returned snapshot hash', () async {
      final repo = FakeReportRepository();
      final renderer = FakeReportRenderer(pages: 3);
      final store = MemoryRefreshStore();
      final out = await _publisher(repo, renderer, store).publish(
        propertyId: pid,
        config: config,
      );
      expect(repo.publishes, hasLength(1));
      expect(repo.attaches.single.hash, 'abc123');
      expect(repo.attaches.single.pages, 3);
      expect(out.pages, 3);
      expect(out.report.linkToken, ReportFixtures.token);
      // The file carries the code and the link.
      expect(renderer.inputs.single.code, ReportFixtures.code);
      expect(renderer.inputs.single.link, isNotNull);
      expect(store.records[pid], isNotNull);
    });

    test('a stale attach (KL302) republishes exactly once', () async {
      final repo = StaleOnceRepository();
      final out = await _publisher(
        repo,
        FakeReportRenderer(),
        MemoryRefreshStore(),
      ).publish(propertyId: pid, config: config);
      expect(repo.publishCalls, 2);
      expect(repo.attachAttempts, 2);
      expect(out.report.pdfPath, isNotNull);
    });

    test('a second stale answer is rethrown', () async {
      final repo = _AlwaysStale();
      await expectLater(
        _publisher(repo, FakeReportRenderer(), MemoryRefreshStore())
            .publish(propertyId: pid, config: config),
        throwsA(isA<ReportStaleSnapshotException>()),
      );
      expect(repo.attempts, 2);
    });

    test('Emergency on never publishes a link', () async {
      final repo = FakeReportRepository();
      final emergency = ReportPresets.forPurpose(ReportPurpose.me);
      await expectLater(
        _publisher(repo, FakeReportRenderer(), MemoryRefreshStore())
            .publish(propertyId: pid, config: emergency),
        throwsA(isA<ReportEmergencyNotLinkableException>()),
      );
      expect(repo.publishes, isEmpty);
    });
  });

  group('ReportRefresher', () {
    final t0 = DateTime(2026, 10, 5, 9);

    Future<({ReportRefresher r, FakeReportRepository repo, MemoryRefreshStore store})>
    arrange({
      required DateTime checkedAt,
      required ReportSnapshot recorded,
      ReportSnapshot? current,
      HomeReport? active,
    }) async {
      final repo = FakeReportRepository(
        homeSnapshot: current ?? recorded,
        active: active ?? ReportFixtures.row(),
      );
      final store = MemoryRefreshStore();
      store.records[pid] = RefreshRecord(
        checkedAt: checkedAt,
        fingerprint: ReportFingerprint.of(recorded),
        configJson: jsonEncode(config.toJson()),
      );
      final now = checkedAt.add(const Duration(hours: 7));
      final publisher = _publisher(repo, FakeReportRenderer(), store, now: now);
      return (
        r: ReportRefresher(
          repository: repo,
          publisher: publisher,
          store: store,
          now: () => now,
        ),
        repo: repo,
        store: store,
      );
    }

    test('nothing recorded: skipped', () async {
      final repo = FakeReportRepository();
      final store = MemoryRefreshStore();
      final r = ReportRefresher(
        repository: repo,
        publisher: _publisher(repo, FakeReportRenderer(), store),
        store: store,
      );
      expect(await r.maybeRefresh(pid), RefreshOutcome.skipped);
      expect(repo.builds, isEmpty);
    });

    test('checked less than 6 hours ago: throttled, no build', () async {
      final snap = ReportFixtures.home(ReportPurpose.sell);
      final a = await arrange(checkedAt: t0, recorded: snap);
      final soon = ReportRefresher(
        repository: a.repo,
        publisher: _publisher(a.repo, FakeReportRenderer(), a.store),
        store: a.store,
        now: () => t0.add(const Duration(hours: 5, minutes: 59)),
      );
      expect(await soon.maybeRefresh(pid), RefreshOutcome.throttled);
      expect(a.repo.builds, isEmpty);
    });

    test('same hash after 6 hours: unchanged, no republish', () async {
      final snap = ReportFixtures.home(ReportPurpose.sell);
      final a = await arrange(checkedAt: t0, recorded: snap);
      expect(await a.r.maybeRefresh(pid), RefreshOutcome.unchanged);
      expect(a.repo.builds, hasLength(1));
      expect(a.repo.publishes, isEmpty);
      // The check time moved forward, so the next launch is throttled.
      expect(a.store.records[pid]!.checkedAt.isAfter(t0), isTrue);
    });

    test('a changed record republishes, re-renders and attaches', () async {
      final before = ReportFixtures.home(ReportPurpose.sell);
      final json = ReportFixtures.homeJson(ReportPurpose.sell);
      (json['glance'] as Map<String, dynamic>)['record_percent'] = 91;
      final a = await arrange(
        checkedAt: t0,
        recorded: before,
        current: ReportSnapshot.fromJson(json),
      );
      expect(await a.r.maybeRefresh(pid), RefreshOutcome.republished);
      expect(a.repo.publishes, hasLength(1));
      expect(a.repo.attaches, hasLength(1));
    });

    test('a frozen or turned-off report is never refreshed', () async {
      final snap = ReportFixtures.home(ReportPurpose.sell);
      final frozen = await arrange(
        checkedAt: t0,
        recorded: snap,
        active: ReportFixtures.row().copyWith(mode: ReportMode.frozen),
      );
      expect(await frozen.r.maybeRefresh(pid), RefreshOutcome.skipped);
      final off = await arrange(
        checkedAt: t0,
        recorded: snap,
        active: ReportFixtures.row(revokedAt: '2026-10-01T00:00:00Z'),
      );
      expect(await off.r.maybeRefresh(pid), RefreshOutcome.skipped);
    });

    test('a failure (Premium lapsed) is swallowed', () async {
      final snap = ReportFixtures.home(ReportPurpose.sell);
      final a = await arrange(checkedAt: t0, recorded: snap);
      a.repo.failWith = const ReportPremiumRequiredException();
      expect(await a.r.maybeRefresh(pid), RefreshOutcome.failed);
    });
  });

  group('ReportFingerprint', () {
    test('same content, same hash; the generated date is ignored', () {
      final a = ReportFixtures.home(ReportPurpose.sell);
      final b = a.copyWith(generatedOn: DateTime(2027, 1, 1));
      expect(ReportFingerprint.of(a), ReportFingerprint.of(b));
    });

    test('different content, different hash', () {
      final json = ReportFixtures.homeJson(ReportPurpose.sell);
      (json['glance'] as Map<String, dynamic>)['tasks_on_time'] = 40;
      expect(
        ReportFingerprint.of(ReportFixtures.home(ReportPurpose.sell)),
        isNot(ReportFingerprint.of(ReportSnapshot.fromJson(json))),
      );
    });
  });

  group('ReportPhotoLoader', () {
    test('only the owner\'s paths are fetched, compressed, capped', () async {
      final source = FakeFileSource();
      final json = ReportFixtures.homeJson(ReportPurpose.sell);
      final items = (json['improvements'] as Map)['items'] as List;
      (items[0] as Map)['pair'] = {
        'before_path': 'me/p/before.jpg',
        'after_path': 'someone-else/p/after.jpg',
      };
      source.files['me/p/before.jpg'] = Uint8List.fromList([1, 2, 3]);
      source.files['someone-else/p/after.jpg'] = Uint8List.fromList([9]);
      final loader = ReportPhotoLoader(
        source: source,
        userId: 'me',
        compress: (b) async => Uint8List.fromList([...b, 0]),
      );
      final out = await loader.load(ReportSnapshot.fromJson(json));
      expect(out.keys, ['me/p/before.jpg']);
      expect(out['me/p/before.jpg'], [1, 2, 3, 0]);
      expect(source.asked.any((a) => a.contains('someone-else')), isFalse);
    });

    test('signed out: nothing is fetched', () async {
      final source = FakeFileSource();
      final out = await ReportPhotoLoader(source: source, userId: null)
          .load(ReportFixtures.home(ReportPurpose.sell));
      expect(out, isEmpty);
      expect(source.asked, isEmpty);
    });
  });

  group('ReportZip', () {
    test('unique safe names; owner paths only; null when empty', () async {
      const docs = [
        ReportDocument(id: '1', title: 'Furnace warranty', filePath: 'me/a.pdf'),
        ReportDocument(id: '2', title: 'Furnace warranty', filePath: 'me/b.pdf'),
        ReportDocument(id: '3', title: 'Other', filePath: 'you/c.pdf'),
      ];
      expect(ReportZip.namesFor(docs).keys, [
        'Furnace warranty.pdf',
        'Furnace warranty (2).pdf',
        'Other.pdf',
      ]);
      final source = FakeFileSource()
        ..files['me/a.pdf'] = Uint8List.fromList([1])
        ..files['you/c.pdf'] = Uint8List.fromList([2]);
      final zip = await ReportZip.build(
        documents: docs,
        source: source,
        userId: 'me',
      );
      expect(zip, isNotNull);
      expect(source.asked, isNot(contains('documents/you/c.pdf')));
      expect(
        await ReportZip.build(documents: docs, source: FakeFileSource(), userId: 'me'),
        isNull,
      );
    });
  });
}

class _AlwaysStale extends FakeReportRepository {
  int attempts = 0;

  @override
  Future<HomeReport> attachPdf({
    required String id,
    required Uint8List pdf,
    required int pages,
    required String snapshotHash,
  }) async {
    attempts++;
    throw const ReportStaleSnapshotException();
  }
}
