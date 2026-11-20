import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:printing/printing.dart';

import '../../../core/theme/aurora_report_c.dart';
import '../models/report_snapshot.dart';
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
  ) => compute(_renderEntry, _RenderArgs(snapshot, input));

  @override
  Future<List<Uint8List>> rasterize(Uint8List pdf) async {
    final out = <Uint8List>[];
    await for (final page in Printing.raster(
      pdf,
      dpi: AuroraReportC.rasterDpi,
    )) {
      out.add(await page.toPng());
    }
    return out;
  }
}
