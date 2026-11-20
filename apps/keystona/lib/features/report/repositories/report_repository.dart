import 'dart:typed_data';

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_snapshot.dart';

/// Data access for the Home History Report. Failures surface as
/// `ReportException` subclasses (see `models/report_errors.dart`).
abstract class ReportRepository {
  /// Builds the snapshot the preview and the PDF render from.
  Future<ReportSnapshot> build(String propertyId, ReportConfig config);

  /// Builds a one-project page snapshot.
  Future<ReportSnapshot> buildProject(
    String projectId,
    ProjectPageConfig config,
  );

  /// Publishes (or republishes: same row, same token) the home report.
  /// Premium only. Throws [ReportEmergencyNotLinkableException] when the
  /// Emergency section is on.
  Future<HomeReport> publish({
    required String propertyId,
    required ReportConfig config,
    ReportMode mode = ReportMode.live,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  });

  /// Publishes (or republishes) the one-project link. Premium only.
  Future<HomeReport> publishProject({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  });

  /// Uploads [pdf] to `reports/{uid}/{id}/report.pdf` and binds it to
  /// [snapshotHash]. Throws [ReportStaleSnapshotException] when the server's
  /// snapshot moved on.
  Future<HomeReport> attachPdf({
    required String id,
    required Uint8List pdf,
    required int pages,
    required String snapshotHash,
  });

  Future<HomeReport> updateLink({
    required String id,
    ReportMode? mode,
    ReportExpiry? expiry,
    DateTime? closingDate,
  });

  /// Turns the link off at once. Needs no Premium. False when nothing changed.
  Future<bool> revoke(String id);

  /// The property's active (not revoked) home report, or null.
  Future<HomeReport?> activeForProperty(String propertyId);

  /// The project's active one-project link, or null.
  Future<HomeReport?> activeForProject(String projectId);
}
