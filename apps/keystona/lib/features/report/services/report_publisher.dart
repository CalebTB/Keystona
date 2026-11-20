import 'dart:convert';
import 'dart:typed_data';

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_errors.dart';
import '../repositories/report_repository.dart';
import 'pdf/report_render_input.dart';
import 'report_fingerprint.dart';
import 'report_link.dart';
import 'report_photo_loader.dart';
import 'report_refresh_store.dart';
import 'report_renderer.dart';

/// A published report with the PDF that was attached to it.
class PublishedReport {
  const PublishedReport({
    required this.report,
    required this.pdf,
    required this.pages,
  });

  final HomeReport report;
  final Uint8List pdf;
  final int pages;
}

/// publish -> render the PDF from the returned snapshot -> attach it with the
/// returned snapshot hash. A stale attach (KL302) republishes once. Plain Dart:
/// every dependency comes in through the constructor.
class ReportPublisher {
  ReportPublisher({
    required this.repository,
    required this.renderer,
    required this.photos,
    required this.store,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ReportRepository repository;
  final ReportRenderer renderer;
  final ReportPhotoLoader photos;
  final ReportRefreshStore store;
  final DateTime Function() _now;

  Future<PublishedReport> publish({
    required String propertyId,
    required ReportConfig config,
    ReportMode mode = ReportMode.live,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async {
    if (config.sections.emergency) {
      throw const ReportEmergencyNotLinkableException();
    }
    for (var attempt = 0; ; attempt++) {
      final row = await repository.publish(
        propertyId: propertyId,
        config: config,
        mode: mode,
        expiry: expiry,
        closingDate: closingDate,
      );
      final snapshot =
          row.snapshot ?? await repository.build(propertyId, config);
      final input = ReportRenderInput(
        code: row.code,
        link: ReportLink.linkFor(row.linkToken),
        updatedOn: mode == ReportMode.live ? _now() : null,
        photos: await photos.load(snapshot),
      );
      final rendered = await renderer.render(snapshot, input);
      try {
        final attached = await repository.attachPdf(
          id: row.id,
          pdf: rendered.bytes,
          pages: rendered.pages,
          snapshotHash: row.snapshotHash ?? '',
        );
        await store.write(
          propertyId,
          RefreshRecord(
            checkedAt: _now(),
            fingerprint: ReportFingerprint.of(snapshot),
            configJson: jsonEncode(config.toJson()),
            mode: mode.wire,
            expiry: expiry.wire,
            closingDate: closingDate?.toIso8601String().split('T')[0],
          ),
        );
        return PublishedReport(
          report: attached.copyWith(
            linkToken: attached.linkToken.isEmpty
                ? row.linkToken
                : attached.linkToken,
            code: attached.code.isEmpty ? row.code : attached.code,
          ),
          pdf: rendered.bytes,
          pages: rendered.pages,
        );
      } on ReportStaleSnapshotException {
        // The records changed while the PDF was being made: once more.
        if (attempt >= 1) rethrow;
      }
    }
  }
}
