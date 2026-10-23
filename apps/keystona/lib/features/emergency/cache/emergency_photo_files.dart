import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../../core/theme/aurora_emergency_cache.dart';

/// Photo files kept on the phone, keyed by the storage `file_path` (signed
/// URLs expire, so they are never a key).
abstract interface class EmergencyPhotoFiles {
  /// Absolute path of the saved file, or null when it is not on the phone.
  Future<String?> localPath(String filePath);

  Future<void> save(String filePath, Uint8List bytes);

  /// Downloads [url] to the file for [filePath]. False on any failure.
  Future<bool> download(String filePath, String url);

  Future<void> delete(String filePath);

  /// Deletes every saved file whose key is not in [keep].
  Future<void> retainOnly(Set<String> keep);
}

/// [EmergencyPhotoFiles] in the app documents directory.
class DiskEmergencyPhotoFiles implements EmergencyPhotoFiles {
  /// Pass [root] in tests; the app uses [onDevice].
  DiskEmergencyPhotoFiles(Future<Directory> Function() root) : _root = root;

  /// `<documents>/emergency_photos`.
  factory DiskEmergencyPhotoFiles.onDevice() =>
      DiskEmergencyPhotoFiles(() async {
        final docs = await getApplicationDocumentsDirectory();
        return Directory('${docs.path}/$folder');
      });

  static const String folder = 'emergency_photos';
  static const Duration _downloadTimeout =
      EmergencyCacheTimings.photoDownloadTimeout;

  final Future<Directory> Function() _root;

  /// The file for [filePath], or null when the key could escape the folder.
  Future<File?> _file(String filePath) async {
    final parts = filePath.split('/');
    if (filePath.isEmpty ||
        filePath.startsWith('/') ||
        parts.any((p) => p.isEmpty || p == '..' || p == '.')) {
      return null;
    }
    final root = await _root();
    return File('${root.path}/$filePath');
  }

  @override
  Future<String?> localPath(String filePath) async {
    final file = await _file(filePath);
    if (file == null || !await file.exists()) return null;
    return file.path;
  }

  @override
  Future<void> save(String filePath, Uint8List bytes) async {
    final file = await _file(filePath);
    if (file == null) return;
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<bool> download(String filePath, String url) async {
    final file = await _file(filePath);
    if (file == null) return false;
    final client = HttpClient()..connectionTimeout = _downloadTimeout;
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close().timeout(_downloadTimeout);
      if (response.statusCode != HttpStatus.ok) return false;
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response.timeout(_downloadTimeout)) {
        builder.add(chunk);
      }
      await save(filePath, builder.takeBytes());
      return true;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> delete(String filePath) async {
    final file = await _file(filePath);
    if (file != null && await file.exists()) await file.delete();
  }

  @override
  Future<void> retainOnly(Set<String> keep) async {
    final root = await _root();
    if (!await root.exists()) return;
    final prefix = '${root.path}/';
    await for (final entity in root.list(recursive: true)) {
      if (entity is! File) continue;
      final key = entity.path.startsWith(prefix)
          ? entity.path.substring(prefix.length)
          : entity.path;
      if (!keep.contains(key)) await entity.delete();
    }
  }
}
