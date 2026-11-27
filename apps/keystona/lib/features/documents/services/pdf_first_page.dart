
import 'package:flutter/foundation.dart';
import 'package:pdfx/pdfx.dart';

import '../../../core/theme/aurora_motion.dart';

/// Renders page 1 of a PDF to image bytes. The one place a first page is
/// drawn for a preview (the peek and the detail preview card share it).
abstract final class PdfFirstPage {
  /// Page 1 of [data] as an image [pixelWidth] px wide, or null when the
  /// document has no page to draw. Throws when the PDF cannot be opened.
  static Future<Uint8List?> render(
    Uint8List data, {
    required double pixelWidth,
  }) => (override ?? _render)(data, pixelWidth);

  /// Tests swap the platform renderer for a fake.
  @visibleForTesting
  static Future<Uint8List?> Function(Uint8List data, double pixelWidth)?
  override;

  static Future<Uint8List?> _render(Uint8List data, double pixelWidth) async {
    final doc = await PdfDocument.openData(data);
    try {
      final page = await doc.getPage(1);
      try {
        final image = await page.render(
          width: pixelWidth,
          height: pixelWidth * page.height / page.width,
          backgroundColor: AuroraMotionDocs.pdfPageBackground,
        );
        return image?.bytes;
      } finally {
        await page.close();
      }
    } finally {
      await doc.close();
    }
  }
}
