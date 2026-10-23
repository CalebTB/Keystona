import 'package:supabase_flutter/supabase_flutter.dart';

/// A PDF in the Document Vault the user can link to a policy or appliance.
typedef LinkableDocument = ({String id, String name});

/// The PDFs a policy can link to. Needs a connection.
abstract interface class InsuranceDocumentsRepository {
  Future<List<LinkableDocument>> fetchPdfs();
}

/// Supabase implementation: PDF documents of the user's property.
class SupabaseInsuranceDocumentsRepository
    implements InsuranceDocumentsRepository {
  SupabaseInsuranceDocumentsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<LinkableDocument>> fetchPdfs() async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final property = await _client
        .from('properties')
        .select('id')
        .eq('user_id', user.id)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (property == null) return [];
    final rows = await _client
        .from('documents')
        .select('id, name')
        .eq('property_id', property['id'] as String)
        .eq('mime_type', 'application/pdf')
        .isFilter('deleted_at', null)
        .order('name');
    return [
      for (final r in (rows as List<dynamic>).cast<Map<String, dynamic>>())
        (id: r['id'] as String, name: r['name'] as String),
    ];
  }
}
