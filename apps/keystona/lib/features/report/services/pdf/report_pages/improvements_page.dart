import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_pdf_copy.dart';
import '../pdf_kit.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// "Improvements": the projects the owner chose, each with its before and
/// after photos, cost, who did it and how well it is documented.
abstract final class ImprovementsPage {
  static pw.Page build(PdfContext c) {
    final items = c.snapshot.improvements ?? const <ProjectEntry>[];
    return c.sectionPage(
      (_) => [
        c.title(ReportPdfCopy.improvementsTitle),
        for (final p in items) _entry(c, p),
        c.gap(AuroraReportA.sectionGap),
        c.text(ReportPdfCopy.improvementsNote, c.small),
      ],
    );
  }

  static pw.Widget _badge(PdfContext c, String label, {required bool after}) =>
      pw.Container(
        padding: const pw.EdgeInsets.all(AuroraReportC.badgePad),
        decoration: pw.BoxDecoration(
          color: PdfKit.color(after ? AuroraReportA.lime : AuroraReportA.paper),
          borderRadius: const pw.BorderRadius.all(
            pw.Radius.circular(AuroraReportC.badgeRadius),
          ),
        ),
        child: c.text(label, c.mono),
      );

  static pw.Widget _photo(PdfContext c, ProjectPair pair) => pw.Row(
    children: [
      pw.Stack(
        alignment: pw.Alignment.bottomLeft,
        children: [
          c.photo(
            pair.beforePath,
            w: AuroraReportC.thumbWidth,
            h: AuroraReportC.thumbHeight,
          ),
          _badge(c, ReportPdfCopy.before, after: false),
        ],
      ),
      pw.Stack(
        alignment: pw.Alignment.bottomRight,
        children: [
          c.photo(
            pair.afterPath,
            w: AuroraReportC.thumbWidth,
            h: AuroraReportC.thumbHeight,
          ),
          _badge(c, ReportPdfCopy.after, after: true),
        ],
      ),
    ],
  );

  static String _when(ProjectEntry p) {
    final parts = <String>[
      if (p.finishedOn != null) ReportFormat.monthYear(p.finishedOn!),
      if (p.durationDays != null) ReportPdfCopy.duration(p.durationDays!),
    ];
    return parts.join(' · ');
  }

  static String _what(ProjectEntry p) {
    final parts = <String>[
      ...p.contractors,
      if (p.docs.hasPermit) ReportPdfCopy.permitOnFile,
      if (p.docs.hasWarranty) ReportPdfCopy.warrantyOnFile,
      if (p.docs.ownerReported && p.contractors.isEmpty) ReportPdfCopy.ownerDid,
    ];
    return parts.join(' · ');
  }

  static pw.Widget _entry(PdfContext c, ProjectEntry p) {
    final cost = ReportFormat.money(p.cost);
    final inProgress = p.status != 'completed';
    final documented = !p.docs.ownerReported && !inProgress;
    final label = inProgress
        ? ReportPdfCopy.inProgress(p.phaseDone, p.phaseTotal)
        : (p.docs.paidLines > 0 && !p.docs.ownerReported
              ? ReportPdfCopy.documentedOf(
                  p.docs.documentedLines,
                  p.docs.paidLines,
                )
              : ReportPdfCopy.ownerReportedUpper);
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: AuroraReportA.sectionGap),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (p.pair != null) ...[
            _photo(c, p.pair!),
            c.gapW(AuroraReportA.footerGap),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(child: c.text(p.name, c.bold)),
                    if (cost != null) c.text(cost, c.bold),
                  ],
                ),
                if (_when(p).isNotEmpty) c.text(_when(p), c.small),
                if (_what(p).isNotEmpty) c.text(_what(p), c.small),
                c.gap(),
                c.trust(documented, label, style: c.mono),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
