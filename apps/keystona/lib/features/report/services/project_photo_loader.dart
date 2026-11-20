import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Signs storage paths of the owner's bucket in one call (path -> URL). The
/// projects photos repository does this with the signed-in user's session.
typedef SignPhotoUrls =
    Future<Map<String, String>> Function(List<String> paths);

/// Downloads one signed URL.
typedef FetchPhotoBytes = Future<Uint8List> Function(Uri url);

/// Shrinks a photo to a JPEG no wider than [maxWidth], dropping EXIF.
typedef ShrinkPhoto = Future<Uint8List> Function(Uint8List bytes, int maxWidth);

/// Loads project photos for a PDF or an image: only paths of one project,
/// only through signed URLs of the signed-in user (never `Image.network`,
/// never a public URL). A photo that fails is left out; the page renders
/// without it.
class ProjectPhotoLoader {
  ProjectPhotoLoader({
    required this.sign,
    FetchPhotoBytes? fetch,
    ShrinkPhoto? shrink,
  }) : _fetch = fetch ?? _httpFetch,
       _shrink = shrink ?? _nativeShrink;

  final SignPhotoUrls sign;
  final FetchPhotoBytes _fetch;
  final ShrinkPhoto _shrink;

  /// Widest photo a PDF keeps (about 200 dpi at half a Letter page).
  static const int pdfMaxWidth = 1200;

  /// Position of the project id in `{user}/{property}/{project}/{file}`.
  static const int _projectSegment = 2;
  static const int _minSegments = 4;

  /// True for `{user}/{property}/{projectId}/{file}` with no traversal.
  static bool belongsTo(String path, String projectId) {
    final parts = path.split('/');
    return parts.length >= _minSegments &&
        parts.every((p) => p.isNotEmpty && p != '.' && p != '..') &&
        parts[_projectSegment] == projectId;
  }

  /// Storage path -> JPEG bytes for every path of [projectId] that loads.
  Future<Map<String, Uint8List>> load(
    String projectId,
    Iterable<String?> paths, {
    int maxWidth = pdfMaxWidth,
  }) async {
    final wanted = {
      for (final p in paths)
        if (p != null && belongsTo(p, projectId)) p,
    }.toList();
    if (wanted.isEmpty) return const {};
    final urls = await sign(wanted);
    final out = <String, Uint8List>{};
    for (final path in wanted) {
      final raw = urls[path];
      if (raw == null) continue;
      try {
        final bytes = await _fetch(Uri.parse(raw));
        out[path] = await _shrink(bytes, maxWidth);
      } catch (_) {
        // note: a photo that will not load is left off the page
      }
    }
    return out;
  }

  static Future<Uint8List> _httpFetch(Uri url) async {
    if (url.scheme != 'https') throw ArgumentError('Signed URLs are https');
    final client = HttpClient();
    try {
      final request = await client.getUrl(url);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('photo ${response.statusCode}');
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } finally {
      client.close();
    }
  }

  static const int _jpegQuality = 80;

  static Future<Uint8List> _nativeShrink(Uint8List bytes, int maxWidth) =>
      FlutterImageCompress.compressWithList(
        bytes,
        minWidth: maxWidth,
        minHeight: maxWidth,
        quality: _jpegQuality,
        keepExif: false,
      );
}
