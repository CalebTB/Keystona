import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../report_link.dart';
import '../pdf_kit.dart';
import 'report_format.dart';

/// One-page sign for the open house: address, the QR and the report id.
Future<Uint8List> buildSignPdf({
  required String street,
  required Uri link,
  required String code,
}) async {
  final fonts = await PdfKit.loadFonts();
  final doc = PdfKit.newDocument();
  doc.addPage(
    pw.Page(
      pageTheme: PdfKit.pageTheme(fonts),
      build: (_) => pw.Center(
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Text(ReportFormat.safe(street), style: PdfKit.heading(fonts)),
            pw.SizedBox(height: AuroraReportA.sectionGap),
            PdfKit.qr(link.toString(), size: AuroraReportA.qrSize * 3),
            pw.SizedBox(height: AuroraReportA.sectionGap),
            pw.Text(ReportLink.displayCode(code), style: PdfKit.mono(fonts)),
          ],
        ),
      ),
    ),
  );
  return Uint8List.fromList(await doc.save());
}
