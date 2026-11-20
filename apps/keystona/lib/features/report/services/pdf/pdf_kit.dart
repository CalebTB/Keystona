import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/theme/aurora_report_a.dart';
import '../../report_copy.dart';
import '../report_link.dart';
import 'pdf_font_data.dart';

/// Fonts for one PDF.
class ReportFonts {
  const ReportFonts({
    required this.regular,
    required this.bold,
    required this.mono,
  });

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font mono;
}

/// Shared building blocks for the report PDFs (home report and project page):
/// fonts, colours, the page frame, header and footer, QR and trust marks.
abstract final class PdfKit {
  static const PdfPageFormat pageFormat = PdfPageFormat.letter;

  /// The PDF cannot embed the platform font, so it uses the bundled Inter and
  /// JetBrains Mono (D16). The built-in Helvetica covers Latin-1 only and
  /// drops "•", "–" and curly quotes. Pass [data] when rendering in a
  /// background isolate; null loads it (main isolate only). "✓" and "○" are
  /// drawn as vectors, see [trustMark].
  static Future<ReportFonts> loadFonts([PdfFontData? data]) async {
    final d = data ?? await PdfFontData.load();
    return ReportFonts(
      regular: pw.Font.ttf(ByteData.sublistView(d.regular)),
      bold: pw.Font.ttf(ByteData.sublistView(d.bold)),
      mono: pw.Font.ttf(ByteData.sublistView(d.mono)),
    );
  }

  static PdfColor color(Color c) => PdfColor.fromInt(c.toARGB32());

  static pw.Document newDocument({String? title}) =>
      pw.Document(title: title, creator: ReportCopy.pdfCreator);

  static pw.PageTheme pageTheme(ReportFonts fonts) => pw.PageTheme(
    pageFormat: pageFormat,
    margin: const pw.EdgeInsets.all(AuroraReportA.pageMargin),
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
  );

  // Text styles.
  static pw.TextStyle body(ReportFonts f) => pw.TextStyle(
    font: f.regular,
    fontSize: AuroraReportA.bodySize,
    color: color(AuroraReportA.ink),
  );

  static pw.TextStyle small(ReportFonts f) => pw.TextStyle(
    font: f.regular,
    fontSize: AuroraReportA.smallSize,
    color: color(AuroraReportA.inkSoft),
  );

  static pw.TextStyle heading(ReportFonts f) => pw.TextStyle(
    font: f.bold,
    fontSize: AuroraReportA.headingSize,
    color: color(AuroraReportA.ink),
  );

  static pw.TextStyle mono(ReportFonts f) => pw.TextStyle(
    font: f.mono,
    fontSize: AuroraReportA.monoSize,
    letterSpacing: AuroraReportA.monoLetterSpacing,
    color: color(AuroraReportA.inkSoft),
  );

  /// Top of every page: the wordmark left, `REPORT KS-7HX2Q · OCT 5, 2026`
  /// right.
  static pw.Widget header(
    ReportFonts f, {
    required String code,
    required String dateLabel,
  }) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(ReportCopy.brand, style: heading(f)),
      pw.Text(
        ReportCopy.pdfHeaderRight(ReportLink.displayCode(code), dateLabel),
        style: mono(f),
      ),
    ],
  );

  /// Bottom of every page: `1428 ELM HOLLOW LN · HOME HISTORY REPORT` left,
  /// `1 / 3` right.
  static pw.Widget footer(
    pw.Context context,
    ReportFonts f, {
    required String addressLine,
    String label = ReportCopy.pdfFooterLabel,
  }) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text('${addressLine.toUpperCase()} · $label', style: mono(f)),
      pw.Text('${context.pageNumber} / ${context.pagesCount}', style: mono(f)),
    ],
  );

  /// QR code for [data] (the report link).
  static pw.Widget qr(String data, {double size = AuroraReportA.qrSize}) =>
      pw.BarcodeWidget(
        barcode: pw.Barcode.qrCode(),
        data: data,
        width: size,
        height: size,
        color: color(AuroraReportA.ink),
        drawText: false,
      );

  /// `✓ Documented` (olive check) or `○ Owner-reported` (open ring), drawn as
  /// as vectors so the marks match the kit at any size.
  static pw.Widget trustMark({required bool documented}) => pw.SizedBox(
    width: AuroraReportA.checkSize,
    height: AuroraReportA.checkSize,
    child: pw.CustomPaint(
      painter: (canvas, size) {
        if (documented) {
          canvas
            ..setStrokeColor(color(AuroraReportA.olive))
            ..setLineWidth(AuroraReportA.checkStroke)
            ..moveTo(0, size.y * 0.45)
            ..lineTo(size.x * 0.4, size.y * 0.1)
            ..lineTo(size.x, size.y * 0.9)
            ..strokePath();
        } else {
          canvas
            ..setStrokeColor(color(AuroraReportA.inkSoft))
            ..setLineWidth(AuroraReportA.ringStroke)
            ..drawEllipse(size.x / 2, size.y / 2, size.x / 2, size.y / 2)
            ..strokePath();
        }
      },
    ),
  );

  /// The key under the cover: documented vs owner-reported.
  static pw.Widget trustKey(ReportFonts f) => pw.Row(
    children: [
      trustMark(documented: true),
      pw.SizedBox(width: AuroraReportA.rowGap),
      pw.Text(ReportCopy.pdfTrustDocumented, style: small(f)),
      pw.SizedBox(width: AuroraReportA.sectionGap),
      trustMark(documented: false),
      pw.SizedBox(width: AuroraReportA.rowGap),
      pw.Text(ReportCopy.pdfTrustOwnerReported, style: small(f)),
    ],
  );
}
