import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_pdf_copy.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// "Maintenance log": every entry on one line (flows over as many pages as
/// it needs).
abstract final class LogPage {
  static pw.Page build(PdfContext c) {
    final entries = c.snapshot.log ?? const <LogEntry>[];
    return c.sectionPage(
      (_) => [
        c.title(ReportPdfCopy.logTitle),
        _row(
          c,
          date: c.monoLabel(ReportPdfCopy.colDate),
          entry: c.monoLabel(ReportPdfCopy.colEntry),
          who: c.monoLabel(ReportPdfCopy.colProvider),
          cost: c.monoLabel(ReportPdfCopy.colCost),
        ),
        for (final e in entries) _entry(c, e),
      ],
    );
  }

  static pw.Widget _row(
    PdfContext c, {
    required pw.Widget date,
    required pw.Widget entry,
    required pw.Widget who,
    required pw.Widget cost,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: AuroraReportC.tableRuleGap),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: AuroraReportC.dateColumn, child: date),
        pw.Expanded(flex: 3, child: entry),
        pw.Expanded(flex: 2, child: who),
        pw.SizedBox(
          width: AuroraReportC.costColumn,
          child: pw.Align(alignment: pw.Alignment.centerRight, child: cost),
        ),
      ],
    ),
  );

  static pw.Widget _entry(PdfContext c, LogEntry e) {
    final cost = ReportFormat.money(e.cost);
    return pw.Column(
      children: [
        c.rule(),
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: AuroraReportC.tableRuleGap),
          child: _row(
            c,
            date: c.text(
              e.date == null ? '' : ReportFormat.monthYear(e.date!),
              c.small,
            ),
            entry: c.trust(e.documented, e.title, style: c.body),
            who: c.text(e.provider ?? '', c.small),
            cost: c.text(cost ?? '', c.body),
          ),
        ),
      ],
    );
  }
}
