import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_copy.dart';
import '../../../report_pdf_copy.dart';
import '../../report_link.dart';
import '../pdf_kit.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// Page 1, "The house at a glance": coral band, four stat tiles, what is
/// worth knowing, the trust key and the QR / verify note.
abstract final class CoverPage {
  static pw.Page build(PdfContext c) {
    final g = c.snapshot.glance ?? const ReportGlance();
    final p = c.snapshot.property;
    return pw.MultiPage(
      pageTheme: PdfKit.pageTheme(c.fonts),
      header: (_) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: AuroraReportA.headerGap),
        child: c.header(),
      ),
      footer: c.footer,
      build: (_) => [
        _band(c, p),
        c.gap(AuroraReportA.sectionGap),
        _stats(c, g),
        c.gap(AuroraReportA.sectionGap),
        if (g.worthKnowing.isNotEmpty) ..._worth(c, g),
        c.gap(AuroraReportA.sectionGap),
        c.trustKey(),
        c.gap(AuroraReportA.sectionGap),
        _closing(c),
      ],
    );
  }

  static pw.Widget _band(PdfContext c, ReportProperty p) {
    final line = ReportFormat.propertyLine(
      city: p.city,
      state: p.state,
      zip: p.zip,
      yearBuilt: p.yearBuilt,
      squareFeet: p.squareFeet,
      bedrooms: p.bedrooms,
      bathrooms: p.bathrooms,
      climateZone: p.climateZone,
    );
    final onCoral = PdfKit.color(AuroraReportA.paper);
    return pw.Container(
      height: AuroraReportC.coverBandHeight,
      width: double.infinity,
      decoration: pw.BoxDecoration(
        color: PdfKit.color(AuroraReportA.coral),
        borderRadius: const pw.BorderRadius.all(
          pw.Radius.circular(AuroraReportA.coverBandRadius),
        ),
      ),
      padding: const pw.EdgeInsets.all(AuroraReportA.coverBandPad),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          c.text(ReportCopy.pdfFooterLabel, c.mono.copyWith(color: onCoral)),
          c.text(
            p.street ?? '',
            pw.TextStyle(
              font: c.fonts.bold,
              fontSize: AuroraReportA.titleSize,
              color: onCoral,
            ),
          ),
          if (line.isNotEmpty) c.text(line, c.small.copyWith(color: onCoral)),
          if (c.input.updatedOn != null)
            c.text(
              ReportPdfCopy.updatedOn(
                ReportFormat.dayLabel(c.input.updatedOn!),
              ),
              c.small.copyWith(color: onCoral),
            ),
        ],
      ),
    );
  }

  static pw.Widget _tile(
    PdfContext c,
    String value,
    String sub, {
    bool good = false,
  }) {
    final color = good ? AuroraReportA.olive : AuroraReportA.ink;
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(AuroraReportC.statTilePad),
        decoration: pw.BoxDecoration(
          borderRadius: const pw.BorderRadius.all(
            pw.Radius.circular(AuroraReportC.statTileRadius),
          ),
          border: pw.Border.all(
            color: PdfKit.color(
              good ? AuroraReportA.olive : AuroraReportA.rule,
            ),
            width: AuroraReportC.noteBoxBorder,
          ),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            c.text(
              value,
              pw.TextStyle(
                font: c.fonts.bold,
                fontSize: AuroraReportC.statValueSize,
                color: PdfKit.color(color),
              ),
            ),
            c.text(sub, c.small),
          ],
        ),
      ),
    );
  }

  static pw.Widget _stats(PdfContext c, ReportGlance g) {
    final spent = ReportFormat.money(g.improvementsSpent);
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _tile(
              c,
              '${g.recordPercent}%',
              ReportPdfCopy.statProofSub(g.entriesDocumented),
              good: true,
            ),
            c.gapW(AuroraReportC.statTileGap),
            _tile(
              c,
              '${g.tasksOnTime} of ${g.tasksTotal}',
              ReportPdfCopy.statOnTime,
            ),
          ],
        ),
        c.gap(AuroraReportC.statTileGap),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _tile(
              c,
              spent ?? '${g.improvementsCount}',
              ReportPdfCopy.statImprovements(
                g.improvementsCount,
                spent != null,
              ),
            ),
            c.gapW(AuroraReportC.statTileGap),
            _tile(c, '${g.warrantiesActive}', ReportPdfCopy.statWarranties),
          ],
        ),
      ],
    );
  }

  static List<pw.Widget> _worth(PdfContext c, ReportGlance g) => [
    c.monoLabel(ReportPdfCopy.worthKnowing),
    c.gap(),
    for (final w in g.worthKnowing.take(AuroraReportC.worthKnowingCap)) ...[
      c.box(
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            c.text(
              w.band == 'past'
                  ? ReportPdfCopy.pastLife(w.name)
                  : ReportPdfCopy.endOfLife(w.name),
              c.bold,
            ),
            c.gap(AuroraReportA.rowGap / 2),
            c.text(
              ReportPdfCopy.worthSub(
                w.installedYear,
                ReportFormat.money(w.replacementCost),
              ),
              c.small,
            ),
          ],
        ),
        border: PdfKit.color(AuroraReportA.amber),
      ),
      c.gap(),
    ],
  ];

  static pw.Widget _closing(PdfContext c) {
    final link = c.input.link;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        c.rule(),
        c.gap(AuroraReportA.footerGap),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (link != null) ...[
              PdfKit.qr(link.toString()),
              c.gapW(AuroraReportA.footerGap),
            ],
            pw.Expanded(
              child: c.text(
                [
                  if (c.hasCode && link != null)
                    ReportPdfCopy.verifyNote(
                      c.codeLabel,
                      ReportLink.displayUrl(
                        link,
                        keepStart: AuroraReportC.linkKeepStart,
                        keepEnd: AuroraReportC.linkKeepEnd,
                      ),
                    ),
                  ReportPdfCopy.coverNote,
                ].join(' '),
                c.small,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
