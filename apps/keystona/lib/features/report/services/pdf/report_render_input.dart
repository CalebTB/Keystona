import 'dart:typed_data';

import 'pdf_font_data.dart';

/// Everything the PDF builders need beyond the snapshot. The caller loads the
/// bytes first, so the builders stay pure and run in an isolate.
class ReportRenderInput {
  const ReportRenderInput({
    required this.code,
    this.link,
    this.updatedOn,
    this.photos = const {},
    this.attachments = const {},
    this.fonts,
  });

  /// Font bytes. Required when rendering in a background isolate (the asset
  /// bundle is main-isolate only); on the main isolate null loads them.
  final PdfFontData? fonts;

  /// This input with [fonts] set.
  ReportRenderInput withFonts(PdfFontData fonts) => ReportRenderInput(
    code: code,
    link: link,
    updatedOn: updatedOn,
    photos: photos,
    attachments: attachments,
    fonts: fonts,
  );

  /// Public report id, 5 characters (shown `KS-7HX2Q`).
  final String code;

  /// The public link (QR and footer). Null for a file with no link
  /// (Emergency section on).
  final Uri? link;

  /// Shown as "Updated {date}" on the cover of a live report.
  final DateTime? updatedOn;

  /// Storage path -> downscaled JPEG bytes (EXIF already stripped).
  final Map<String, Uint8List> photos;

  /// Document `filePath` -> original bytes, for "Add them to the end".
  final Map<String, Uint8List> attachments;
}
