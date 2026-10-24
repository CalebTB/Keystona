import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared by every Supabase Projects repository: the signed-in user, the
/// user's property (cached per user) and small query helpers.
class ProjectsContext {
  ProjectsContext(this.client);

  final SupabaseClient client;
  String? _propertyUserId;
  String? _propertyId;

  /// The signed-in user's id. Every child row insert carries it as
  /// `user_id` (`project_documents` uses `linked_by`).
  String userId() {
    final user = client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    return user.id;
  }

  Future<String?> propertyIdOrNull() async {
    final userId = this.userId();
    if (_propertyUserId == userId && _propertyId != null) return _propertyId;
    final row = await client
        .from('properties')
        .select('id')
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    _propertyUserId = userId;
    return _propertyId = row['id'] as String;
  }

  Future<String> propertyIdOrThrow() async =>
      await propertyIdOrNull() ?? (throw const NoProjectsPropertyException());

  static List<Map<String, dynamic>> rows(Object? data) =>
      (data as List<dynamic>).cast<Map<String, dynamic>>();
}

/// Thrown when the signed-in user has no property yet (Projects shows its
/// empty state).
class NoProjectsPropertyException implements Exception {
  const NoProjectsPropertyException();
}
