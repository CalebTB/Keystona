import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/time_zone_sync.dart';

part 'time_zone_sync_provider.g.dart';

/// Saves the device time zone to the profile. Tests override it with a
/// [TimeZoneSync] built from fakes.
@riverpod
TimeZoneSync timeZoneSync(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return TimeZoneSync(
    device: const FlutterDeviceTimeZoneSource(),
    store: SupabaseProfileTimeZoneStore(SupabaseService.client),
  );
}
