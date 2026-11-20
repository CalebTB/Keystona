import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_errors.dart';
import '../models/report_snapshot.dart';
import '../repositories/report_repository.dart';
import 'pair_image_composer.dart';
import 'pdf/pdf_font_data.dart';
import 'pdf/project_page.dart';
import 'pdf/report_render_input.dart';
import 'project_photo_loader.dart';
import 'report_link.dart';

/// Renders the project page PDF. Injected so tests skip the isolate.
typedef ProjectPdfRenderer =
    Future<Uint8List> Function(ReportSnapshot s, ReportRenderInput input);

/// The ProjectShare work that is not UI: publish a one-project link and bind
/// its PDF, or make the before / after picture. Plain Dart; the sheet reads it
/// through a provider so tests override it.
class ProjectShareService {
  ProjectShareService({
    required this.repository,
    required this.photos,
    ProjectPdfRenderer? render,
  }) : _render = render ?? _renderInIsolate;

  final ReportRepository repository;
  final ProjectPhotoLoader photos;
  final ProjectPdfRenderer _render;

  /// Publishes the link (same row and token on a republish), renders the PDF
  /// from the snapshot the server returned and binds it to that snapshot's
  /// hash. A stale hash (KL302) means the project changed while rendering: the
  /// whole thing runs once more, then gives up.
  Future<HomeReport> publishLink({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
  }) async {
    for (var attempt = 0; ; attempt++) {
      final row = await repository.publishProject(
        projectId: projectId,
        config: config,
        expiry: expiry,
      );
      final snapshot = row.snapshot;
      final hash = row.snapshotHash;
      if (snapshot == null || hash == null) {
        throw const ReportInvalidException('missing_snapshot');
      }
      final pair = snapshot.project?.pair;
      final loaded = await photos.load(projectId, [
        pair?.beforePath,
        pair?.afterPath,
      ]);
      final pdf = await _render(
        snapshot,
        ReportRenderInput(
          code: row.code,
          link: ReportLink.linkFor(row.linkToken),
          updatedOn: snapshot.generatedOn,
          photos: loaded,
        ),
      );
      try {
        return await repository.attachPdf(
          id: row.id,
          pdf: pdf,
          pages: 1,
          snapshotHash: hash,
        );
      } on ReportStaleSnapshotException {
        if (attempt >= 1) rethrow;
      }
    }
  }

  /// The pair as one image. Null when either photo cannot be loaded.
  Future<ComposedPair?> composePair({
    required String projectId,
    required String beforePath,
    required String afterPath,
    required String beforeLabel,
    required String afterLabel,
  }) async {
    final loaded = await photos.load(projectId, [beforePath, afterPath]);
    final before = loaded[beforePath];
    final after = loaded[afterPath];
    if (before == null || after == null) return null;
    return PairImageComposer.compose(
      before: before,
      after: after,
      beforeLabel: beforeLabel,
      afterLabel: afterLabel,
    );
  }

  static Future<Uint8List> _renderInIsolate(
    ReportSnapshot s,
    ReportRenderInput input,
  ) async => compute(_build, (s, input.withFonts(await PdfFontData.load())));

  static Future<Uint8List> _build((ReportSnapshot, ReportRenderInput) m) =>
      buildProjectPdf(m.$1, m.$2);
}
