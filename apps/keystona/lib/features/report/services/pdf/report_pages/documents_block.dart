import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../report_pdf_copy.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// "Documents on file": titles and dates of the eligible documents (the
/// files themselves never go in the PDF; "Add them to the end" is deferred).
abstract final class DocumentsBlock {
  static List<pw.Widget> build(PdfContext c) {
    final docs = c.snapshot.documents?.items ?? const [];
    if (docs.isEmpty) return const [];
    return [
      c.gap(AuroraReportA.sectionGap),
      c.monoLabel(ReportPdfCopy.documentsTitle),
      c.gap(),
      for (final d in docs)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: AuroraReportA.rowGap),
          child: pw.Row(
            children: [
              pw.SizedBox(
                width: AuroraReportC.dateColumn,
                child: c.text(
                  d.date == null ? '' : ReportFormat.monthYear(d.date!),
                  c.small,
                ),
              ),
              pw.Expanded(child: c.text(d.title, c.body)),
              if (d.type != null) c.text(d.type!, c.small),
            ],
          ),
        ),
    ];
  }
}
