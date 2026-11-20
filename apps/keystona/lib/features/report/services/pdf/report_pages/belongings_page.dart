import 'package:pdf/widgets.dart' as pw;

import '../../../../../core/theme/aurora_report_a.dart';
import '../../../../../core/theme/aurora_report_c.dart';
import '../../../models/report_snapshot.dart';
import '../../../report_pdf_copy.dart';
import 'pdf_context.dart';
import 'report_format.dart';

/// "Belongings & photos": items by room with their photos, for a claim.
abstract final class BelongingsPage {
  static pw.Page build(PdfContext c) {
    final rooms = c.snapshot.belongings ?? const <BelongingRoom>[];
    return c.sectionPage(
      (_) => [
        c.title(ReportPdfCopy.belongingsTitle),
        for (final r in rooms) ...[
          c.monoLabel(r.room.toUpperCase()),
          c.gap(),
          for (final i in r.items) _item(c, i),
          c.gap(AuroraReportA.sectionGap),
        ],
      ],
    );
  }

  static pw.Widget _item(PdfContext c, BelongingItem i) {
    final sub = [
      ?i.brand,
      ?i.model,
      if (i.purchaseYear != null) '${i.purchaseYear}',
      ?i.serial,
    ].join(' · ');
    final value = ReportFormat.money(i.value);
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: AuroraReportA.footerGap),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                c.text(i.name, c.bold),
                if (sub.isNotEmpty) c.text(sub, c.small),
              ],
            ),
          ),
          if (value != null) c.text(value, c.body),
          for (final path in i.photos.take(2)) ...[
            c.gapW(),
            c.photo(
              path,
              w: AuroraReportC.thumbWidth,
              h: AuroraReportC.thumbHeight,
            ),
          ],
        ],
      ),
    );
  }
}
