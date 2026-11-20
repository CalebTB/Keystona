import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads private storage files the owner may read (RLS: `{uid}/...` only).
/// Injected so tests never touch Supabase.
abstract interface class ReportFileSource {
  /// The file's bytes, or null when it cannot be read.
  Future<Uint8List?> download(String bucket, String path);
}

class SupabaseReportFileSource implements ReportFileSource {
  const SupabaseReportFileSource(this._client);

  final SupabaseClient _client;

  @override
  Future<Uint8List?> download(String bucket, String path) async {
    try {
      return await _client.storage.from(bucket).download(path);
    } on Object {
      // A missing photo leaves a grey box; it never blocks the report.
      return null;
    }
  }
}
