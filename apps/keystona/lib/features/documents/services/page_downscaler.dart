import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../../core/theme/aurora_docs_ocr.dart';
import 'ocr_function_client.dart';

/// Turns a scanned file into what gets sent for reading.
abstract interface class PageDownscaler {
  Future<OcrPage> prepare(File file);
}

/// Shrinks images in a background isolate; PDFs go as they are.
class IsolatePageDownscaler implements PageDownscaler {
  const IsolatePageDownscaler();

  static const String pdfType = 'application/pdf';
  static const String jpegType = 'image/jpeg';

  @override
  Future<OcrPage> prepare(File file) async {
    final bytes = await file.readAsBytes();
    if (file.path.toLowerCase().endsWith('.pdf')) {
      return OcrPage(bytes: bytes, mediaType: pdfType);
    }
    return OcrPage(
      bytes: await compute(downscalePage, bytes),
      mediaType: jpegType,
    );
  }
}

/// Resizes so the longest side is at most [AuroraOcrRules.maxPageSide] and
/// re-encodes as JPEG. Never enlarges. Top-level so it can run in an isolate.
Uint8List downscalePage(Uint8List bytes) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    throw const FormatException('Unreadable page image');
  }
  if (decoded == null) throw const FormatException('Unreadable page image');
  var image = img.bakeOrientation(decoded);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > AuroraOcrRules.maxPageSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: AuroraOcrRules.maxPageSide)
        : img.copyResize(image, height: AuroraOcrRules.maxPageSide);
  }
  return Uint8List.fromList(
    img.encodeJpg(image, quality: AuroraOcrRules.jpegQuality),
  );
}
