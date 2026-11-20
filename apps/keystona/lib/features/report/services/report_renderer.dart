import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:printing/printing.dart';

import '../../../core/theme/aurora_report_c.dart';
import '../models/report_snapshot.dart';
import 'pdf/pdf_font_data.dart';
import 'pdf/report_pdf.dart';
import 'pdf/report_render_input.dart';

/// Renders the report PDF and rasterises it for the Preview. Injected so
/// widget tests never run the PDF engine or the platform rasteriser.
abstract interface class ReportRenderer {
  Future<RenderedReport> render(
    ReportSnapshot snapshot,
    ReportRenderInput input,
  );

  /// One PNG per page.
  Future<List<Uint8List>> rasterize(Uint8List pdf);
}

class _RenderArgs {
  const _RenderArgs(this.snapshot, this.input);
  final ReportSnapshot snapshot;
  final ReportRenderInput input;
}

Future<RenderedReport> _renderEntry(_RenderArgs a) =>
    renderReport(a.snapshot, a.input);

/// Renders in a background isolate (1 to 3 s with photos).
class IsolateReportRenderer implements ReportRenderer {
  const IsolateReportRenderer();

  @override
  Future<RenderedReport> render(
    ReportSnapshot snapshot,
    ReportRenderInput input,
  ) async => compute(
    _renderEntry,
    _RenderArgs(snapshot, input.withFonts(await PdfFontData.load())),
  );

  @override
  Future<List<Uint8List>> rasterize(Uint8List pdf) async {
    // printing's raster() fires its platform call without awaiting it: when
    // the plugin is missing the error is unhandled and the stream never
    // closes, so check first (info() catches it) and time out each page.
    if (!(await Printing.info()).canRaster) {
      throw StateError('pdf_raster_unavailable');
    }
    final out = <Uint8List>[];
    final pages = Printing.raster(pdf, dpi: AuroraReportC.rasterDpi).timeout(
      AuroraReportC.rasterPageTimeout,
      onTimeout: (sink) {
        sink.addError(StateError('pdf_raster_timeout'));
        sink.close();
      },
    );
    await for (final page in pages) {
      out.add(await page.toPng());
    }
    return out;
  }
}
