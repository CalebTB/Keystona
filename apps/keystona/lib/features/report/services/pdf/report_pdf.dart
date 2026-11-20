import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../models/report_snapshot.dart';
import 'pdf_kit.dart';
import 'report_pages/belongings_page.dart';
import 'report_pages/cover_page.dart';
import 'report_pages/emergency_page.dart';
import 'report_pages/improvements_page.dart';
import 'report_pages/log_page.dart';
import 'report_pages/pdf_context.dart';
import 'report_pages/systems_page.dart';
import 'report_render_input.dart';
import '../../report_copy.dart';

/// A finished PDF and how many pages it has (the server records both).
class RenderedReport {
  const RenderedReport({required this.bytes, required this.pages});

  final Uint8List bytes;
  final int pages;
}

/// Renders the Home History Report. Pure: everything it needs is in the
/// snapshot and [input], so it runs in an isolate.
Future<Uint8List> buildReportPdf(
  ReportSnapshot s,
  ReportRenderInput input, {
  bool compress = true,
}) async => (await renderReport(s, input, compress: compress)).bytes;

/// Same as [buildReportPdf] but also returns the page count.
Future<RenderedReport> renderReport(
  ReportSnapshot s,
  ReportRenderInput input, {
  bool compress = true,
}) async {
  final fonts = await PdfKit.loadFonts(input.fonts);
  final c = PdfContext(fonts: fonts, snapshot: s, input: input);
  final sec = s.config.sections;
  final doc = pw.Document(
    title: ReportCopy.pdfTitle,
    creator: ReportCopy.pdfCreator,
    compress: compress,
  );
  void add(bool on, pw.Page Function(PdfContext) page) {
    if (on) doc.addPage(page(c));
  }

  add(sec.glance && s.glance != null, CoverPage.build);
  add(sec.systems && s.systems != null, SystemsPage.build);
  add(sec.improvements && s.improvements != null, ImprovementsPage.build);
  add(sec.log && s.log != null, LogPage.build);
  add(sec.belongings && s.belongings != null, BelongingsPage.build);
  add(sec.emergency && s.emergency != null, EmergencyPage.build);
  if (doc.document.pdfPageList.pages.isEmpty) {
    // Every section off: still a valid one-page file.
    doc.addPage(CoverPage.build(c));
  }
  final pages = doc.document.pdfPageList.pages.length;
  final bytes = await doc.save();
  return RenderedReport(bytes: Uint8List.fromList(bytes), pages: pages);
}
