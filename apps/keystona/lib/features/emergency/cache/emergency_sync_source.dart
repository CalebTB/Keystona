import 'package:supabase_flutter/supabase_flutter.dart';

import 'emergency_bundle.dart';

/// Where a full refresh comes from. Tests pass a fake.
abstract interface class EmergencySyncSource {
  Future<EmergencyBundle> fetch();
}

/// Calls the `emergency-hub-sync` Edge Function.
class SupabaseEmergencySyncSource implements EmergencySyncSource {
  SupabaseEmergencySyncSource(this._client);

  static const String functionName = 'emergency-hub-sync';

  final SupabaseClient _client;

  @override
  Future<EmergencyBundle> fetch() async {
    final session = _client.auth.currentSession;
    if (session == null) throw Exception('Not authenticated');
    final response = await _client.functions.invoke(
      functionName,
      headers: {'Authorization': 'Bearer ${session.accessToken}'},
    );
    final data = response.data;
    if (data is! Map) throw Exception('Unexpected $functionName response');
    final json = Map<String, dynamic>.from(data);
    if (json.containsKey('error')) throw Exception('$functionName failed');
    return EmergencyBundle.fromJson(json);
  }
}
