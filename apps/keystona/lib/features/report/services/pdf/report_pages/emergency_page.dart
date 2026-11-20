import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_pdf_copy.dart';
import 'pdf_context.dart';

/// "Emergency info": shutoffs, contacts (companies only unless the owner
/// label is off) and the masked policy. Only ever in a PDF file.
abstract final class EmergencyPage {
  static pw.Page build(PdfContext c) {
    final e = c.snapshot.emergency ?? const ReportEmergency();
    final ins = e.insurance;
    return c.sectionPage(
      (_) => [
        c.title(ReportPdfCopy.emergencyTitle),
        if (e.shutoffs.isNotEmpty) ...[
          c.monoLabel(ReportPdfCopy.shutoffs),
          c.gap(),
          for (final s in e.shutoffs)
            _line(c, s.utility, [?s.location, ?s.valveType].join(' · ')),
          c.gap(AuroraReportA.sectionGap),
        ],
        if (e.contacts.isNotEmpty) ...[
          c.monoLabel(ReportPdfCopy.contacts),
          c.gap(),
          for (final k in e.contacts)
            _line(c, k.category, [?k.company, ?k.name].join(' · ')),
          c.gap(AuroraReportA.sectionGap),
        ],
        if (ins != null) ...[
          c.monoLabel(ReportPdfCopy.insurance),
          c.gap(),
          _line(
            c,
            ins.carrier ?? '',
            [
              ?ins.policyType,
              if (ins.policy != null) ReportPdfCopy.policy(ins.policy!),
            ].join(' · '),
          ),
        ],
      ],
    );
  }

  static pw.Widget _line(PdfContext c, String name, String detail) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: AuroraReportA.rowGap),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(flex: 2, child: c.text(name, c.bold)),
            pw.Expanded(flex: 4, child: c.text(detail, c.body)),
          ],
        ),
      );
}
