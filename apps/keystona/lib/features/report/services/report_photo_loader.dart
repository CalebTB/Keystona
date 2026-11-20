import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../../../core/theme/aurora_report_c.dart';
import '../models/report_snapshot.dart';
import 'report_file_source.dart';

/// Downscales and re-encodes a photo (EXIF and GPS are dropped).
typedef PhotoCompressor = Future<Uint8List?> Function(Uint8List bytes);

Future<Uint8List?> _compressWithPlugin(Uint8List bytes) =>
    FlutterImageCompress.compressWithList(
      bytes,
      minWidth: AuroraReportC.photoMaxEdge,
      minHeight: AuroraReportC.photoMaxEdge,
      quality: AuroraReportC.photoQuality,
      format: CompressFormat.jpeg,
    );

/// Loads the photos a report embeds: only paths under the signed-in owner's
/// folder, at most [AuroraReportC.photoCap], each downscaled. Photos are
/// embedded in the PDF, never linked.
class ReportPhotoLoader {
  ReportPhotoLoader({
    required this.source,
    required this.userId,
    PhotoCompressor? compress,
  }) : _compress = compress ?? _compressWithPlugin;

  final ReportFileSource source;
  final String? userId;
  final PhotoCompressor _compress;

  static const String projectBucket = 'project-photos';
  static const String itemBucket = 'item-photos';

  /// Storage path -> bucket for every photo the snapshot references.
  static Map<String, String> pathsIn(ReportSnapshot s) {
    final paths = <String, String>{};
    for (final p in s.improvements ?? const <ProjectEntry>[]) {
      for (final path in [p.pair?.beforePath, p.pair?.afterPath]) {
        if (path != null) paths[path] = projectBucket;
      }
    }
    for (final room in s.belongings ?? const <BelongingRoom>[]) {
      for (final item in room.items) {
        for (final path in item.photos.take(2)) {
          paths[path] = itemBucket;
        }
      }
    }
    return paths;
  }

  Future<Map<String, Uint8List>> load(ReportSnapshot s) async {
    final uid = userId;
    if (uid == null) return const {};
    final wanted = pathsIn(s).entries
        .where((e) => e.key.startsWith('$uid/'))
        .take(AuroraReportC.photoCap)
        .toList();
    final loaded = await Future.wait([
      for (final e in wanted) _one(e.value, e.key),
    ]);
    return {
      for (var i = 0; i < wanted.length; i++)
        if (loaded[i] != null) wanted[i].key: loaded[i]!,
    };
  }

  Future<Uint8List?> _one(String bucket, String path) async {
    final raw = await source.download(bucket, path);
    if (raw == null) return null;
    try {
      return await _compress(raw);
    } on Object {
      return null;
    }
  }
}
