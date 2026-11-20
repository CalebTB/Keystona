import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Rect;
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_errors.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/pdf/report_pdf.dart';
import 'package:keystona/features/report/services/pdf/report_render_input.dart';
import 'package:keystona/features/report/services/report_file_source.dart';
import 'package:keystona/features/report/services/report_refresh_store.dart';
import 'package:keystona/features/report/services/report_renderer.dart';
import 'package:keystona/features/report/services/report_sharer.dart';

import 'fake_report_repository.dart';
import 'report_fixtures.dart';

/// A valid 1x1 PNG, so `Image.memory` decodes in widget tests.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Renders instantly with fixed output. Set [gate] to hold the render open
/// (the Preview skeleton), or [fail] to make it throw.
class FakeReportRenderer implements ReportRenderer {
  FakeReportRenderer({this.pages = 3});

  final int pages;
  Completer<void>? gate;
  Object? fail;
  final List<ReportRenderInput> inputs = [];

  @override
  Future<RenderedReport> render(
    ReportSnapshot snapshot,
    ReportRenderInput input,
  ) async {
    inputs.add(input);
    await gate?.future;
    final error = fail;
    if (error != null) throw error;
    return RenderedReport(bytes: Uint8List(1200000), pages: pages);
  }

  @override
  Future<List<Uint8List>> rasterize(Uint8List pdf) async =>
      [for (var i = 0; i < pages; i++) tinyPng];
}

/// Returns no files (the report renders with grey photo boxes).
class FakeFileSource implements ReportFileSource {
  final Map<String, Uint8List> files = {};
  final List<String> asked = [];

  @override
  Future<Uint8List?> download(String bucket, String path) async {
    asked.add('$bucket/$path');
    return files[path];
  }
}

class MemoryRefreshStore implements ReportRefreshStore {
  final Map<String, RefreshRecord> records = {};

  @override
  Future<RefreshRecord?> read(String propertyId) async => records[propertyId];

  @override
  Future<void> write(String propertyId, RefreshRecord record) async =>
      records[propertyId] = record;

  @override
  Future<void> clear(String propertyId) async => records.remove(propertyId);
}

/// Records what the sheet hands to the system.
class FakeReportSharer implements ReportSharer {
  final List<Uri> links = [];
  final List<String> copied = [];
  final List<({String name, String mime, int bytes})> files = [];
  final List<String> printed = [];

  @override
  Future<void> shareLink(Uri link, {Rect? origin}) async => links.add(link);

  @override
  Future<void> copy(String text) async => copied.add(text);

  @override
  Future<void> shareFile(
    Uint8List bytes,
    String fileName,
    String mimeType, {
    Rect? origin,
  }) async => files.add((name: fileName, mime: mimeType, bytes: bytes.length));

  @override
  Future<void> printPdf(Uint8List pdf, String jobName) async =>
      printed.add(jobName);
}

/// A repository whose first `attachPdf` reports a stale snapshot (KL302).
class StaleOnceRepository extends FakeReportRepository {
  StaleOnceRepository({super.homeSnapshot});

  int attachAttempts = 0;
  int publishCalls = 0;

  @override
  Future<HomeReport> publish({
    required String propertyId,
    required ReportConfig config,
    ReportMode mode = ReportMode.live,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) {
    publishCalls++;
    return super.publish(
      propertyId: propertyId,
      config: config,
      mode: mode,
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
  }) {
    attachAttempts++;
    if (attachAttempts == 1) throw const ReportStaleSnapshotException();
    return super.attachPdf(
      id: id,
      pdf: pdf,
      pages: pages,
      snapshotHash: snapshotHash,
    );
  }
}

/// A live row with a PDF already attached.
HomeReport liveRowWithPdf() => ReportFixtures.row().copyWith(
  pdfPath: 'u/${ReportFixtures.reportId}/report.pdf',
  pdfPages: 3,
  pdfBytes: 1200000,
);
