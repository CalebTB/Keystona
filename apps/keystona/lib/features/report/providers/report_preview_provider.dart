import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_snapshot.dart';
import '../services/pdf/report_render_input.dart';
import '../services/report_link.dart';
import 'report_providers.dart';
import 'report_services_provider.dart';

part 'report_preview_provider.g.dart';

/// The rendered preview: the real PDF bytes plus one picture per page.
class ReportPreviewData {
  const ReportPreviewData({
    required this.snapshot,
    required this.pdf,
    required this.pages,
    required this.images,
  });

  final ReportSnapshot snapshot;
  final Uint8List pdf;
  final int pages;
  final List<Uint8List> images;
}

/// Builds the snapshot, renders the PDF off the UI thread and rasterises it.
/// Auto-disposed with the Preview screen. A report that is already published
/// keeps its code and link in the file.
@riverpod
Future<ReportPreviewData> reportPreview(
  Ref ref,
  String propertyId,
  ReportConfig config,
) async {
  final snapshot = await ref
      .watch(reportRepositoryProvider)
      .build(propertyId, config);
  HomeReport? active;
  try {
    active = await ref.watch(activeHomeReportProvider(propertyId).future);
  } on Object {
    active = null; // an unreadable link row never blocks the preview
  }
  final linkable = !config.sections.emergency && active != null;
  final input = ReportRenderInput(
    code: active?.code ?? '',
    link: linkable ? ReportLink.linkFor(active.linkToken) : null,
    photos: await ref.watch(reportPhotoLoaderProvider).load(snapshot),
  );
  final renderer = ref.watch(reportRendererProvider);
  final rendered = await renderer.render(snapshot, input);
  return ReportPreviewData(
    snapshot: snapshot,
    pdf: rendered.bytes,
    pages: rendered.pages,
    images: await renderer.rasterize(rendered.bytes),
  );
}
