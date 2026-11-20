import 'package:flutter/painting.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_copy.dart';
import '../../report_link.dart';
import '../pdf_kit.dart';
import '../report_render_input.dart';
import 'report_format.dart';

/// What every section page needs: fonts, data, the code and the frame.
class PdfContext {
  PdfContext({
    required this.fonts,
    required this.snapshot,
    required this.input,
  });

  final ReportFonts fonts;
  final ReportSnapshot snapshot;
  final ReportRenderInput input;

  String get street => snapshot.property.street ?? snapshot.property.city ?? '';
  bool get hasCode => input.code.isNotEmpty;
  String get codeLabel => ReportLink.displayCode(input.code);
  String get dateLabel =>
      ReportFormat.dayLabel(snapshot.generatedOn ?? DateTime.now());

  /// Sanitised text (the built-in font is Latin-1).
  pw.Widget text(String s, pw.TextStyle style, {pw.TextAlign? align}) =>
      pw.Text(ReportFormat.safe(s), style: style, textAlign: align);

  pw.TextStyle get body => PdfKit.body(fonts);
  pw.TextStyle get small => PdfKit.small(fonts);
  pw.TextStyle get mono => PdfKit.mono(fonts);
  pw.TextStyle get heading => PdfKit.heading(fonts);

  pw.TextStyle get bold => pw.TextStyle(
    font: fonts.bold,
    fontSize: AuroraReportA.bodySize,
    color: PdfKit.color(AuroraReportA.ink),
  );

  pw.TextStyle get boldSmall => pw.TextStyle(
    font: fonts.bold,
    fontSize: AuroraReportA.smallSize,
    color: PdfKit.color(AuroraReportA.ink),
  );

  pw.TextStyle colored(pw.TextStyle base, Color color) =>
      base.copyWith(color: PdfKit.color(color));

  pw.Widget gap([double h = AuroraReportA.rowGap]) => pw.SizedBox(height: h);
  pw.Widget gapW([double w = AuroraReportA.rowGap]) => pw.SizedBox(width: w);

  pw.Widget rule() => pw.Container(
    height: AuroraReportA.ruleWidth,
    color: PdfKit.color(AuroraReportA.rule),
  );

  pw.Widget monoLabel(String s) => text(s, mono);

  /// Page header: wordmark left; `REPORT KS-7HX2Q · OCT 5, 2026` right (the
  /// code is left out of a file with no published link).
  pw.Widget header() => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(ReportCopy.brand, style: heading),
      pw.Text(
        hasCode
            ? ReportCopy.pdfHeaderRight(codeLabel, dateLabel)
            : dateLabel.toUpperCase(),
        style: mono,
      ),
    ],
  );

  pw.Widget footer(pw.Context context) =>
      PdfKit.footer(context, fonts, addressLine: ReportFormat.safe(street));

  /// A flowing section: header, a list of children, footer on every page.
  pw.Page sectionPage(List<pw.Widget> Function(pw.Context) build) =>
      pw.MultiPage(
        pageTheme: PdfKit.pageTheme(fonts),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: AuroraReportA.headerGap),
          child: header(),
        ),
        footer: footer,
        build: build,
      );

  /// A section heading.
  pw.Widget title(String s) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: AuroraReportA.sectionGap),
    child: pw.Text(ReportFormat.safe(s), style: heading),
  );

  /// Rounded outlined box.
  pw.Widget box(pw.Widget child, {PdfColor? border}) => pw.Container(
    padding: const pw.EdgeInsets.all(AuroraReportC.noteBoxPad),
    decoration: pw.BoxDecoration(
      borderRadius: const pw.BorderRadius.all(
        pw.Radius.circular(AuroraReportC.noteBoxRadius),
      ),
      border: pw.Border.all(
        color: border ?? PdfKit.color(AuroraReportA.rule),
        width: AuroraReportC.noteBoxBorder,
      ),
    ),
    child: child,
  );

  /// Trust mark followed by [label].
  pw.Widget trust(bool documented, String label, {pw.TextStyle? style}) =>
      pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          PdfKit.trustMark(documented: documented),
          gapW(),
          text(label, style ?? small),
        ],
      );

  /// The key under the cover. Own copy of `PdfKit.trustKey` so the text goes
  /// through [ReportFormat.safe] (the em dash is not in Helvetica).
  pw.Widget trustKey() => pw.Row(
    children: [
      trust(true, ReportCopy.pdfTrustDocumented),
      gapW(AuroraReportA.sectionGap),
      trust(false, ReportCopy.pdfTrustOwnerReported),
    ],
  );

  /// Photo from [ReportRenderInput.photos], or a grey placeholder.
  pw.Widget photo(String? path, {required double w, required double h}) {
    final bytes = path == null ? null : input.photos[path];
    final decoration = pw.BoxDecoration(
      color: PdfKit.color(AuroraReportA.rule),
      borderRadius: const pw.BorderRadius.all(
        pw.Radius.circular(AuroraReportC.badgeRadius),
      ),
    );
    if (bytes == null) {
      return pw.Container(width: w, height: h, decoration: decoration);
    }
    return pw.Container(
      width: w,
      height: h,
      decoration: decoration,
      child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.cover),
    );
  }
}
