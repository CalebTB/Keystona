import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../cache/cached_emergency_repository.dart';
import '../cache/emergency_cache_store.dart';
import '../cache/emergency_connectivity.dart';
import '../cache/emergency_database.dart';
import '../cache/emergency_photo_files.dart';
import '../cache/emergency_sync_service.dart';
import '../cache/emergency_sync_source.dart';
import '../repositories/emergency_repository.dart';
import '../repositories/supabase_emergency_repository.dart';

part 'emergency_repository_provider.g.dart';

/// The on-device SQLite file behind the Emergency cache.
@Riverpod(keepAlive: true)
EmergencyDatabase emergencyDatabase(Ref ref) {
  final db = EmergencyDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
EmergencyCacheStore emergencyCacheStore(Ref ref) =>
    EmergencyCacheStore(ref.watch(emergencyDatabaseProvider));

@Riverpod(keepAlive: true)
EmergencyPhotoFiles emergencyPhotoFiles(Ref ref) =>
    DiskEmergencyPhotoFiles.onDevice();

/// Pulls the full bundle into the cache. Reading this provider once starts the
/// app-open sync and the "connection came back" sync.
@Riverpod(keepAlive: true)
EmergencySyncService emergencySyncService(Ref ref) {
  final service = EmergencySyncService(
    source: SupabaseEmergencySyncSource(SupabaseService.client),
    store: ref.watch(emergencyCacheStoreProvider),
    files: ref.watch(emergencyPhotoFilesProvider),
    connectivity: ref.watch(emergencyConnectivityProvider),
  )..start();
  ref.onDispose(service.dispose);
  return service;
}

/// The data source behind every Emergency provider: Supabase wrapped in the
/// offline cache. Tests override it with `FakeEmergencyRepository`.
///
/// Rebuilt when the signed-in user changes; the cache of another user is
/// emptied before the first read.
@Riverpod(keepAlive: true)
EmergencyRepository emergencyRepository(Ref ref) {
  final userId = ref.watch(
    authStateProvider.select((s) => s.value?.session?.user.id),
  );
  final store = ref.watch(emergencyCacheStoreProvider);
  return CachedEmergencyRepository(
    remote: SupabaseEmergencyRepository(SupabaseService.client),
    store: store,
    files: ref.watch(emergencyPhotoFilesProvider),
    sync: ref.watch(emergencySyncServiceProvider),
    connectivity: ref.watch(emergencyConnectivityProvider),
    ready: store.ensureOwner(userId ?? SupabaseService.client.auth.currentUser?.id),
  );
}
