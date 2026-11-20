import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/report_snapshot.dart';
import 'report_file_source.dart';

/// On-device ZIP of the original files that belong to the report (the
/// eligible documents only). Shared with the PDF; never put on the link (D9).
abstract final class ReportZip {
  static const String documentsBucket = 'documents';

  /// Unique, safe file names: `Furnace warranty.pdf`, `Furnace warranty (2).pdf`.
  static Map<String, ReportDocument> namesFor(Iterable<ReportDocument> docs) {
    final out = <String, ReportDocument>{};
    for (final d in docs) {
      final path = d.filePath;
      if (path == null) continue;
      final dot = path.lastIndexOf('.');
      final ext = dot < 0 || path.length - dot > 6 ? '' : path.substring(dot);
      final stem = d.title.replaceAll(RegExp(r'[^A-Za-z0-9 _-]+'), '').trim();
      final base = stem.isEmpty ? 'Document' : stem;
      var name = '$base$ext';
      var n = 2;
      while (out.containsKey(name)) {
        name = '$base ($n)$ext';
        n++;
      }
      out[name] = d;
    }
    return out;
  }

  /// Null when no file could be read. Only paths under [userId] are fetched.
  static Future<Uint8List?> build({
    required List<ReportDocument> documents,
    required ReportFileSource source,
    required String? userId,
  }) async {
    if (userId == null) return null;
    final eligible = documents.where(
      (d) => d.filePath != null && d.filePath!.startsWith('$userId/'),
    );
    final names = namesFor(eligible);
    final archive = Archive();
    final entries = names.entries.toList();
    final files = await Future.wait([
      for (final e in entries)
        source.download(documentsBucket, e.value.filePath!),
    ]);
    for (var i = 0; i < entries.length; i++) {
      final bytes = files[i];
      if (bytes != null) archive.add(ArchiveFile.bytes(entries[i].key, bytes));
    }
    if (archive.isEmpty) return null;
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }
}
