import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The phone's IANA time zone, e.g. `America/New_York`.
abstract interface class DeviceTimeZoneSource {
  Future<String> current();
}

/// Where the signed-in user's chosen zone is stored (`profiles.timezone`).
abstract interface class ProfileTimeZoneStore {
  Future<String?> stored();
  Future<void> save(String zone);
}

/// Keeps `profiles.timezone` equal to the device's zone. Writes only when
/// the two differ. Throws on failure; the caller treats that as non-fatal.
class TimeZoneSync {
  const TimeZoneSync({required this.device, required this.store});

  final DeviceTimeZoneSource device;
  final ProfileTimeZoneStore store;

  /// True when a write happened.
  Future<bool> sync() async {
    final zone = (await device.current()).trim();
    if (zone.isEmpty) return false;
    if (await store.stored() == zone) return false;
    await store.save(zone);
    return true;
  }
}

class FlutterDeviceTimeZoneSource implements DeviceTimeZoneSource {
  const FlutterDeviceTimeZoneSource();

  @override
  Future<String> current() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;
}

class SupabaseProfileTimeZoneStore implements ProfileTimeZoneStore {
  const SupabaseProfileTimeZoneStore(this._client);

  final SupabaseClient _client;

  String _userId() {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    return user.id;
  }

  @override
  Future<String?> stored() async {
    final row = await _client
        .from('profiles')
        .select('timezone')
        .eq('id', _userId())
        .maybeSingle();
    return row?['timezone'] as String?;
  }

  @override
  Future<void> save(String zone) =>
      _client.from('profiles').update({'timezone': zone}).eq('id', _userId());
}
