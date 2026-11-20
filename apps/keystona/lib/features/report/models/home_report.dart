import 'package:freezed_annotation/freezed_annotation.dart';

import 'report_config.dart';
import 'report_json.dart';
import 'report_snapshot.dart';

part 'home_report.freezed.dart';

/// What a link shows: the data as it changes, or a frozen copy.
enum ReportMode {
  live('live'),
  frozen('frozen');

  const ReportMode(this.wire);
  final String wire;

  static ReportMode fromWire(Object? v) => ReportMode.values.firstWhere(
    (e) => e.wire == v,
    orElse: () => ReportMode.live,
  );
}

/// When a link stops working.
enum ReportExpiry {
  days30('days30'),
  closing('closing'),
  never('never');

  const ReportExpiry(this.wire);
  final String wire;

  static ReportExpiry fromWire(Object? v) => ReportExpiry.values.firstWhere(
    (e) => e.wire == v,
    orElse: () => ReportExpiry.days30,
  );
}

/// One row of `home_reports` (as returned by the publish, attach and update
/// RPCs). [snapshot] is set only by the publish RPCs.
@Freezed(fromJson: false, toJson: false)
abstract class HomeReport with _$HomeReport {
  const HomeReport._();

  const factory HomeReport({
    required String id,
    @Default(ReportKind.home) ReportKind kind,
    String? propertyId,
    String? projectId,

    /// Public id, 5 characters (shown `KS-7HX2Q`).
    required String code,

    /// Secret 22-character link token.
    required String linkToken,
    @Default(ReportPurpose.sell) ReportPurpose purpose,
    @Default(ReportMode.live) ReportMode mode,
    @Default(ReportExpiry.days30) ReportExpiry expiry,
    DateTime? closingDate,
    DateTime? expiresAt,
    DateTime? revokedAt,
    @Default(0) int viewCount,
    DateTime? lastViewedAt,
    String? snapshotHash,
    DateTime? snapshotBuiltAt,
    String? pdfPath,
    int? pdfPages,
    int? pdfBytes,
    String? pdfHash,

    /// True when the stored PDF no longer matches the stored snapshot.
    @Default(false) bool pdfStale,
    DateTime? updatedAt,
    ReportSnapshot? snapshot,
  }) = _HomeReport;

  factory HomeReport.fromJson(Map<String, dynamic> m) {
    final snap = ReportJson.map(m['snapshot']);
    return HomeReport(
      id: ReportJson.str(m['id']) ?? '',
      kind: ReportKind.fromWire(m['kind']),
      propertyId: ReportJson.str(m['property_id']),
      projectId: ReportJson.str(m['project_id']),
      code: ReportJson.str(m['code']) ?? '',
      linkToken: ReportJson.str(m['link_token']) ?? '',
      purpose: ReportPurpose.fromWire(m['purpose']),
      mode: ReportMode.fromWire(m['mode']),
      expiry: ReportExpiry.fromWire(m['expiry']),
      closingDate: ReportJson.date(m['closing_date']),
      expiresAt: ReportJson.date(m['expires_at']),
      revokedAt: ReportJson.date(m['revoked_at']),
      viewCount: ReportJson.integer(m['view_count']) ?? 0,
      lastViewedAt: ReportJson.date(m['last_viewed_at']),
      snapshotHash: ReportJson.str(m['snapshot_hash']),
      snapshotBuiltAt: ReportJson.date(m['snapshot_built_at']),
      pdfPath: ReportJson.str(m['pdf_path']),
      pdfPages: ReportJson.integer(m['pdf_pages']),
      pdfBytes: ReportJson.integer(m['pdf_bytes']),
      pdfHash: ReportJson.str(m['pdf_hash']),
      pdfStale: ReportJson.flag(m['pdf_stale']),
      updatedAt: ReportJson.date(m['updated_at']),
      snapshot: snap == null ? null : ReportSnapshot.fromJson(snap),
    );
  }

  bool get isRevoked => revokedAt != null;

  bool isExpired(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);

  /// A link that still opens.
  bool isActive(DateTime now) => !isRevoked && !isExpired(now);

  bool get hasPdf => pdfPath != null && !pdfStale;
}
