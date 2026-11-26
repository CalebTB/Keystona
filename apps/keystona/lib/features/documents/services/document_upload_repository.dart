import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;
import 'package:uuid/uuid.dart';

import '../../../services/supabase_service.dart';
import '../../subscription/providers/subscription_provider.dart';
import '../models/document.dart';
import '../models/document_quota.dart';
import '../repositories/document_quota_repository.dart';
import 'ocr_function_client.dart';
import 'upload_files.dart';

/// Everything the vault needs to store one new document.
class DocumentUploadRequest {
  const DocumentUploadRequest({
    required this.file,
    required this.mimeType,
    required this.name,
    required this.categoryId,
    required this.pageCount,
    required this.tags,
    this.expirationDate,
    this.notes,
    this.linkedSystemId,
    this.linkedApplianceId,
  });

  final File file;
  final String mimeType;
  final String name;
  final String categoryId;
  final int pageCount;
  final List<String> tags;
  final DateTime? expirationDate;
  final String? notes;
  final String? linkedSystemId;
  final String? linkedApplianceId;
}

/// Stores a new document: file in the private bucket, row in `documents`.
abstract interface class DocumentUploadRepository {
  /// Uploads [request] and returns the saved document.
  ///
  /// [onProgress] gets 0.0 to 1.0. When [enforceFreeLimit] is true and the
  /// property is at the free plan's limit, throws [DocumentLimitException].
  Future<Document> upload(
    DocumentUploadRequest request, {
    required bool enforceFreeLimit,
    required void Function(double progress) onProgress,
  });
}

/// The storage endpoint refused or dropped the file. Carries no server text
/// (S8: error copy in motion stays generic).
class StorageUploadException implements Exception {
  const StorageUploadException(this.statusCode);

  /// HTTP status, or null when the connection failed.
  final int? statusCode;

  @override
  String toString() => 'StorageUploadException($statusCode)';
}

/// Streams one file to Supabase Storage and reports the bytes actually handed
/// to the socket (D5, S7): the storage client has no progress callback.
abstract final class StreamedStorageUpload {
  /// Signs the request with the current session and streams [file] to
  /// `<bucket>/<path>`. [httpClient] is injected in tests; null uses a client
  /// for this call. Throws [StorageUploadException] when the file is refused
  /// or dropped.
  static Future<void> toBucket({
    required SupabaseClient client,
    required String bucket,
    required String path,
    required File file,
    required int length,
    required String mimeType,
    required void Function(int sent, int total) onBytes,
    http.Client? httpClient,
  }) async {
    // A direct REST call doesn't refresh the token itself.
    var session = client.auth.currentSession;
    if (session == null || session.isExpired) {
      session = (await client.auth.refreshSession()).session;
    }
    if (session == null) throw StateError('Not signed in');
    final http.Client sender = httpClient ?? http.Client();
    try {
      await post(
        client: sender,
        url: Uri.parse('${client.storage.url}/object/$bucket/$path'),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'apikey': client.storage.headers['apikey'] ?? '',
          'content-type': mimeType,
          'x-upsert': 'false',
        },
        file: file,
        length: length,
        onBytes: onBytes,
      );
    } finally {
      if (httpClient == null) sender.close();
    }
  }

  static Future<void> post({
    required http.Client client,
    required Uri url,
    required Map<String, String> headers,
    required File file,
    required int length,
    required void Function(int sent, int total) onBytes,
  }) async {
    final request = http.StreamedRequest('POST', url)
      ..contentLength = length
      ..headers.addAll(headers);
    var sent = 0;
    final counted = file.openRead().map((chunk) {
      sent += chunk.length;
      onBytes(sent, length);
      return chunk;
    });
    final response = client.send(request);
    // Not awaited here: the request only completes once the body is written.
    // A failed file read leaves the body short; the send then fails below.
    request.sink
        .addStream(counted)
        .catchError((Object _) {})
        .whenComplete(request.sink.close)
        .ignore();
    final http.StreamedResponse streamed;
    try {
      streamed = await response;
    } catch (_) {
      throw const StorageUploadException(null);
    }
    await streamed.stream.drain<void>();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw StorageUploadException(streamed.statusCode);
    }
  }
}

/// [DocumentUploadRepository] backed by Supabase.
class SupabaseDocumentUploadRepository implements DocumentUploadRepository {
  SupabaseDocumentUploadRepository({
    this.quota = const SupabaseDocumentQuotaRepository(),
    http.Client? httpClient,
  }) : _http = httpClient;

  /// Counts the documents that use up the free plan.
  final DocumentQuotaRepository quota;

  /// Injected in tests; null uses a client per upload.
  final http.Client? _http;

  // Progress bands: the bytes own most of the bar (D5, S7).
  static const double _afterProperty = 0.02;
  static const double _afterQuota = 0.04;
  static const double _bytesFrom = 0.08;
  static const double _bytesTo = 0.92;

  static const String _bucket = 'documents';
  static const String _columns =
      'id, name, category_id, document_type_id, created_at, updated_at, '
      'expiration_date, thumbnail_path, file_path, file_size_bytes, '
      'mime_type, page_count, ocr_status, notes, linked_system_id, '
      'linked_appliance_id, metadata, tags';

  @override
  Future<Document> upload(
    DocumentUploadRequest request, {
    required bool enforceFreeLimit,
    required void Function(double progress) onProgress,
  }) async {
    final client = SupabaseService.client;
    final user = client.auth.currentUser;
    if (user == null) throw StateError('Not signed in');

    // 1. property_id first.
    onProgress(0);
    final propertyRow = await client
        .from('properties')
        .select('id')
        .eq('user_id', user.id)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (propertyRow == null) throw StateError('No property found');
    final propertyId = propertyRow['id'] as String;

    // 2. Free plan gate.
    onProgress(_afterProperty);
    if (enforceFreeLimit) {
      final used = await quota.usedFor(propertyId);
      if (DocumentQuota.isFull(used)) {
        throw const DocumentLimitException();
      }
    }

    // 3. Shrink big photos.
    onProgress(_afterQuota);
    final uploadFile = await UploadFiles.prepare(
      request.file,
      request.mimeType,
    );

    // 4. File to the private bucket, counting the bytes as they leave.
    onProgress(_bytesFrom);
    final path =
        '${user.id}/$propertyId/${const Uuid().v4()}${UploadFiles.extension(request.mimeType)}';
    final length = await uploadFile.length();
    await StreamedStorageUpload.toBucket(
      client: client,
      httpClient: _http,
      bucket: _bucket,
      path: path,
      file: uploadFile,
      length: length,
      mimeType: request.mimeType,
      onBytes: (sent, total) => onProgress(
        _bytesFrom + (_bytesTo - _bytesFrom) * (total == 0 ? 1 : sent / total),
      ),
    );

    // 5. The row. user_id has no database default.
    onProgress(_bytesTo);
    final row = insertRow(
      request,
      userId: user.id,
      propertyId: propertyId,
      path: path,
      fileSizeBytes: length,
    );
    // The server's free-limit trigger (KL001) becomes a DocumentLimitException.
    final Map<String, dynamic> response;
    try {
      response = await FreeLimits.mapServerLimit(
        () => client.from('documents').insert(row).select(_columns).single(),
      );
    } catch (_) {
      // No row points at the file: remove it so it is not left behind.
      try {
        await client.storage.from(_bucket).remove([path]);
      } catch (_) {
        // note: an orphaned file is harmless; the original error matters more
      }
      rethrow;
    }

    // 6. OCR is secondary: never block the save on it.
    _requestOcr(response['id'] as String);

    onProgress(1);
    return Document.fromJson({
      ...response,
      'user_id': user.id,
      'property_id': propertyId,
    });
  }

  /// The `documents` row for [request]. user_id has no database default, and
  /// tags go in the `tags` TEXT[] column.
  static Map<String, dynamic> insertRow(
    DocumentUploadRequest request, {
    required String userId,
    required String propertyId,
    required String path,
    required int fileSizeBytes,
  }) {
    final notes = request.notes?.trim();
    return {
      'property_id': propertyId,
      'user_id': userId,
      'name': request.name.trim(),
      'category_id': request.categoryId,
      'file_path': path,
      'file_size_bytes': fileSizeBytes,
      'mime_type': request.mimeType,
      'page_count': request.pageCount,
      'expiration_date': request.expirationDate == null
          ? null
          : _dateOnly(request.expirationDate!),
      'notes': (notes == null || notes.isEmpty) ? null : notes,
      'linked_system_id': request.linkedSystemId,
      'linked_appliance_id': request.linkedApplianceId,
      'tags': request.tags,
      'ocr_status': 'pending',
    };
  }

  /// DATE columns take `YYYY-MM-DD`, not a timestamp.
  static String _dateOnly(DateTime date) =>
      date.toIso8601String().split('T').first;

  void _requestOcr(String documentId) =>
      requestStoredDocumentOcr(SupabaseService.client, documentId);
}
