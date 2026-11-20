/// Document reading (the `process-document-ocr` Edge Function): limits that
/// are product and server decisions, not layout.
abstract final class AuroraOcrRules {
  /// Give up on the reading request after this long.
  static const Duration requestTimeout = Duration(seconds: 45);

  /// Longest side of a page image sent for reading, in pixels.
  static const int maxPageSide = 1600;

  /// JPEG quality of a downscaled page (0 to 100).
  static const int jpegQuality = 80;
}
