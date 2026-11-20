import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show Uint8List;

/// Raw TTF bytes for the report PDFs. The built-in PDF fonts only cover
/// Latin-1, so "•" masks, "–" and the curly apostrophes iOS types would drop
/// out; Inter and JetBrains Mono (OFL, licences next to the files) cover them.
///
/// Loaded on the main isolate (the asset bundle is not available in a
/// background isolate) and passed into the render isolate with the input.
class PdfFontData {
  const PdfFontData({
    required this.regular,
    required this.bold,
    required this.mono,
  });

  static const String _dir = 'assets/fonts/pdf';

  final Uint8List regular;
  final Uint8List bold;
  final Uint8List mono;

  static PdfFontData? _cached;

  /// Reads the bundled fonts once per app run.
  static Future<PdfFontData> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    return _cached = PdfFontData(
      regular: await _bytes('Inter-Regular.ttf'),
      bold: await _bytes('Inter-Bold.ttf'),
      mono: await _bytes('JetBrainsMono-Regular.ttf'),
    );
  }

  static Future<Uint8List> _bytes(String file) async {
    final data = await rootBundle.load('$_dir/$file');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
