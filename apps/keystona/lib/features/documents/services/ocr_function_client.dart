import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/aurora_docs_ocr.dart';

/// One page ready to send: image bytes (already downscaled) or a PDF.
class OcrPage {
  const OcrPage({required this.bytes, required this.mediaType});

  final Uint8List bytes;
  final String mediaType;
}

/// What the reader returned for a scan. Any field can be null.
class OcrReading {
  const OcrReading({
    this.textSummary,
    this.name,
    this.category,
    this.expirationDate,
    this.expirationPage,
    this.brand,
    this.model,
    this.serial,
  });

  factory OcrReading.fromJson(Map<String, dynamic> json) => OcrReading(
    textSummary: json['text_summary'] as String?,
    name: json['name'] as String?,
    category: json['category'] as String?,
    expirationDate: json['expiration_date'] as String?,
    expirationPage: (json['expiration_page'] as num?)?.toInt(),
    brand: json['brand'] as String?,
    model: json['model'] as String?,
    serial: json['serial'] as String?,
  );

  final String? textSummary;
  final String? name;
  final String? category;

  /// `YYYY-MM-DD`.
  final String? expirationDate;
  final int? expirationPage;
  final String? brand;
  final String? model;
  final String? serial;
}

/// The network call behind the reading card. Tests use a fake.
abstract interface class OcrFunctionClient {
  /// Throws when the request fails, times out or the reply is unusable.
  Future<OcrReading> readPages(List<OcrPage> pages);
}

/// `Authorization` header for calling an Edge Function as the signed-in user,
/// or null when signed out. `functions.invoke` does not add it on its own.
Map<String, String>? ocrAuthHeaders(SupabaseClient client) {
  final token = client.auth.currentSession?.accessToken;
  if (token == null) return null;
  return {'Authorization': 'Bearer $token'};
}

/// Asks the function to read a stored document in the background. Never
/// blocks and never throws: the document is saved either way.
void requestStoredDocumentOcr(SupabaseClient client, String documentId) {
  try {
    final headers = ocrAuthHeaders(client);
    if (headers == null) return;
    client.functions
        .invoke(
          'process-document-ocr',
          headers: headers,
          body: {'document_id': documentId},
        )
        .ignore();
  } catch (_) {
    // Non-fatal.
  }
}

class SupabaseOcrFunctionClient implements OcrFunctionClient {
  const SupabaseOcrFunctionClient(this._client);

  final SupabaseClient _client;

  @override
  Future<OcrReading> readPages(List<OcrPage> pages) async {
    final headers = ocrAuthHeaders(_client);
    if (headers == null) throw StateError('Not signed in');
    final response = await _client.functions
        .invoke(
          'process-document-ocr',
          headers: headers,
          body: {
            'pages': [
              for (final page in pages)
                {
                  'data': base64Encode(page.bytes),
                  'media_type': page.mediaType,
                },
            ],
          },
        )
        .timeout(AuroraOcrRules.requestTimeout);
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Unexpected reading reply');
    }
    return OcrReading.fromJson(data);
  }
}
