import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Hands things to the system: clipboard, share sheet, printer. Injected so
/// tests record the call instead of opening anything.
abstract interface class ReportSharer {
  /// Copies [link] and opens the share sheet with it.
  Future<void> shareLink(Uri link, {Rect? origin});

  Future<void> copy(String text);

  /// Writes [bytes] to a temp file named [fileName] and shares it.
  Future<void> shareFile(
    Uint8List bytes,
    String fileName,
    String mimeType, {
    Rect? origin,
  });

  /// Opens the print dialog with [pdf].
  Future<void> printPdf(Uint8List pdf, String jobName);
}

class SharePlusReportSharer implements ReportSharer {
  const SharePlusReportSharer();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> shareLink(Uri link, {Rect? origin}) async {
    await copy(link.toString());
    await SharePlus.instance.share(
      ShareParams(uri: link, sharePositionOrigin: origin),
    );
  }

  @override
  Future<void> shareFile(
    Uint8List bytes,
    String fileName,
    String mimeType, {
    Rect? origin,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Future<void> printPdf(Uint8List pdf, String jobName) =>
      Printing.layoutPdf(name: jobName, onLayout: (_) async => pdf);
}
