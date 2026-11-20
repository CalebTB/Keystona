import 'dart:typed_data';

import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/repositories/report_repository.dart';

import 'report_fixtures.dart';

/// In-memory [ReportRepository]. Set [homeSnapshot] / [projectSnapshot] /
/// [active] / [activeProject], read the call logs, set [failWith] to make
/// every call throw. Override `reportRepositoryProvider` with it.
class FakeReportRepository implements ReportRepository {
  FakeReportRepository({
    ReportSnapshot? homeSnapshot,
    ReportSnapshot? projectSnapshot,
    this.active,
    this.activeProject,
  }) : homeSnapshot =
           homeSnapshot ?? ReportFixtures.home(ReportPurpose.sell),
       projectSnapshot = projectSnapshot ?? ReportFixtures.project();

  ReportSnapshot homeSnapshot;
  ReportSnapshot projectSnapshot;
  HomeReport? active;
  HomeReport? activeProject;
  Object? failWith;

  final List<ReportConfig> builds = [];
  final List<ProjectPageConfig> projectBuilds = [];
  final List<ReportConfig> publishes = [];
  final List<ProjectPageConfig> projectPublishes = [];
  final List<({String id, int pages, String hash, int bytes})> attaches = [];
  final List<String> revokes = [];
  int updateCalls = 0;

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<ReportSnapshot> build(String propertyId, ReportConfig config) async {
    _check();
    builds.add(config);
    return homeSnapshot;
  }

  @override
  Future<ReportSnapshot> buildProject(
    String projectId,
    ProjectPageConfig config,
  ) async {
    _check();
    projectBuilds.add(config);
    return projectSnapshot;
  }

  @override
  Future<HomeReport> publish({
    required String propertyId,
    required ReportConfig config,
    ReportMode mode = ReportMode.live,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async {
    _check();
    publishes.add(config);
    return active = ReportFixtures.row().copyWith(
      mode: mode,
      expiry: expiry,
      closingDate: closingDate,
      purpose: config.purpose,
    );
  }

  @override
  Future<HomeReport> publishProject({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async {
    _check();
    projectPublishes.add(config);
    return activeProject = ReportFixtures.row(kind: 'project').copyWith(
      mode: ReportMode.frozen,
      expiry: expiry,
      closingDate: closingDate,
    );
  }

  @override
  Future<HomeReport> attachPdf({
    required String id,
    required Uint8List pdf,
    required int pages,
    required String snapshotHash,
  }) async {
    _check();
    attaches.add((id: id, pages: pages, hash: snapshotHash, bytes: pdf.length));
    final current = active ?? ReportFixtures.row();
    return active = current.copyWith(
      pdfPath: 'u/$id/report.pdf',
      pdfPages: pages,
      pdfBytes: pdf.length,
      pdfStale: false,
    );
  }

  @override
  Future<HomeReport> updateLink({
    required String id,
    ReportMode? mode,
    ReportExpiry? expiry,
    DateTime? closingDate,
  }) async {
    _check();
    updateCalls++;
    final current = active ?? ReportFixtures.row();
    return active = current.copyWith(
      mode: mode ?? current.mode,
      expiry: expiry ?? current.expiry,
      closingDate: closingDate ?? current.closingDate,
    );
  }

  @override
  Future<bool> revoke(String id) async {
    _check();
    revokes.add(id);
    final current = active;
    if (current == null) return false;
    active = null;
    return true;
  }

  @override
  Future<HomeReport?> activeForProperty(String propertyId) async {
    _check();
    return active;
  }

  @override
  Future<HomeReport?> activeForProject(String projectId) async {
    _check();
    return activeProject;
  }
}
