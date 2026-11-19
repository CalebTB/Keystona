import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account_summary.dart';
import '../models/data_export_request.dart';
import 'account_repository.dart';

/// Supabase implementation. RLS and the SECURITY DEFINER RPCs are the auth
/// layer: nothing here trusts a client-supplied user id.
class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  String _userId() {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    return user.id;
  }

  @override
  Future<AccountSummary> summary() async {
    final data = await _client.rpc('get_account_summary');
    return AccountSummary.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<void> updateName(String name) async {
    final userId = _userId();
    await _client
        .from('profiles')
        .update({'display_name': name})
        .eq('id', userId);
    // Keep the sign-up metadata in step; the profile row is the source.
    try {
      await _client.auth.updateUser(UserAttributes(data: {'display_name': name}));
    } catch (_) {}
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = _client.auth.currentUser?.email;
    if (email == null) throw StateError('Not signed in');
    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
    } on AuthException catch (e) {
      final wrong = e.code == 'invalid_credentials' || e.statusCode == '400';
      if (wrong) throw const WrongCurrentPasswordException();
      rethrow;
    }
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<DateTime> requestDeletion() async {
    final data = await _client.rpc('request_account_deletion');
    return DateTime.parse(data as String);
  }

  @override
  Future<bool> cancelDeletion() async {
    final data = await _client.rpc('cancel_account_deletion');
    return data == true;
  }

  @override
  Future<DataExportRequest> requestExport(ExportKind kind) async {
    try {
      final data = await _client.rpc(
        'request_data_export',
        params: {'kind': kind.wire},
      );
      return DataExportRequest.fromJson(Map<String, dynamic>.from(data as Map));
    } on PostgrestException catch (e) {
      if (e.code == 'KL201') throw const ExportAlreadyOpenException();
      if (e.code == 'KL202') throw const ExportRateLimitedException();
      rethrow;
    }
  }

  @override
  Future<DataExportRequest?> latestExport() async {
    final row = await _client
        .from('data_export_requests')
        .select('id, status, kind, requested_at')
        .order('requested_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : DataExportRequest.fromJson(row);
  }

  @override
  Future<void> signOut({bool everywhere = false}) => _client.auth.signOut(
    scope: everywhere ? SignOutScope.global : SignOutScope.local,
  );

  @override
  Future<void> signOutOtherDevices() =>
      _client.auth.signOut(scope: SignOutScope.others);
}
