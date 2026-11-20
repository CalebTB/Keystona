import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_errors.dart';
import 'package:keystona/features/report/services/pdf/report_render_input.dart';
import 'package:keystona/features/report/services/project_photo_loader.dart';
import 'package:keystona/features/report/services/project_share_service.dart';

import '../../support/fake_report_repository.dart';
import '../../support/report_fixtures.dart';

/// Publishes a project row that carries its snapshot, as the RPC does, and can
/// answer the first attach with a stale hash.
class _Repo extends FakeReportRepository {
  _Repo({this.staleAttaches = 0});

  int staleAttaches;

  @override
  Future<HomeReport> publishProject({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async {
    projectPublishes.add(config);
    return HomeReport.fromJson(
      ReportFixtures.rowJson(
        kind: 'project',
        snapshot: ReportFixtures.projectJson(),
      ),
    );
  }

  @override
  Future<HomeReport> attachPdf({
    required String id,
    required Uint8List pdf,
    required int pages,
    required String snapshotHash,
  }) {
    if (staleAttaches > 0) {
      staleAttaches--;
      throw const ReportStaleSnapshotException();
    }
    return super.attachPdf(
      id: id,
      pdf: pdf,
      pages: pages,
      snapshotHash: snapshotHash,
    );
  }
}

ProjectShareService _service(_Repo repo, List<ReportRenderInput> inputs) =>
    ProjectShareService(
      repository: repo,
      photos: ProjectPhotoLoader(
        sign: (paths) async => {
          for (final p in paths) p: 'https://x.example/$p',
        },
        fetch: (_) async => Uint8List.fromList([1]),
        shrink: (b, _) async => b,
      ),
      render: (s, input) async {
        inputs.add(input);
        return Uint8List.fromList([37, 80, 68, 70]);
      },
    );

void main() {
  const config = ProjectPageConfig(showCost: true);

  test(
    'publishes, renders from the returned snapshot, attaches with its hash',
    () async {
      final repo = _Repo();
      final inputs = <ReportRenderInput>[];
      final row = await _service(
        repo,
        inputs,
      ).publishLink(projectId: ReportFixtures.projectId, config: config);
      expect(repo.projectPublishes.single.showCost, isTrue);
      expect(repo.attaches.single.hash, 'abc123');
      expect(repo.attaches.single.pages, 1);
      expect(row.pdfPath, isNotNull);
      expect(inputs.single.code, ReportFixtures.code);
      expect(inputs.single.link.toString(), endsWith(ReportFixtures.token));
    },
  );

  test('a stale snapshot (KL302) republishes once', () async {
    final repo = _Repo(staleAttaches: 1);
    final inputs = <ReportRenderInput>[];
    await _service(
      repo,
      inputs,
    ).publishLink(projectId: ReportFixtures.projectId, config: config);
    expect(repo.projectPublishes, hasLength(2));
    expect(repo.attaches, hasLength(1));
  });

  test('a second stale answer gives up', () async {
    final repo = _Repo(staleAttaches: 2);
    expect(
      _service(
        repo,
        [],
      ).publishLink(projectId: ReportFixtures.projectId, config: config),
      throwsA(isA<ReportStaleSnapshotException>()),
    );
  });

  test('photos load only for this project', () async {
    final repo = _Repo();
    final inputs = <ReportRenderInput>[];
    await _service(
      repo,
      inputs,
    ).publishLink(projectId: ReportFixtures.projectId, config: config);
    // Fixture paths ('u/p/before.jpg') are not under this project: nothing
    // is downloaded, and the page renders without photos.
    expect(inputs.single.photos, isEmpty);
  });
}
