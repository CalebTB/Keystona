import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a link or a picture to the system share sheet. Injected so tests
/// record the call instead of opening it.
abstract interface class ProjectShareLauncher {
  /// Copies [link] to the clipboard and opens the share sheet with it.
  Future<void> shareLink(Uri link, {Rect? origin});

  /// Writes [png] to a temp file and opens the share sheet with it.
  Future<void> shareImage(Uint8List png, String fileName, {Rect? origin});
}

class SharePlusProjectShareLauncher implements ProjectShareLauncher {
  const SharePlusProjectShareLauncher();

  static const String _pngType = 'image/png';

  @override
  Future<void> shareLink(Uri link, {Rect? origin}) async {
    await Clipboard.setData(ClipboardData(text: link.toString()));
    await SharePlus.instance.share(
      ShareParams(uri: link, sharePositionOrigin: origin),
    );
  }

  @override
  Future<void> shareImage(
    Uint8List png,
    String fileName, {
    Rect? origin,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: _pngType)],
        sharePositionOrigin: origin,
      ),
    );
  }
}
