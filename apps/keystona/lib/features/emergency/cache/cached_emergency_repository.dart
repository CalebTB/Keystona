import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../models/emergency_contact.dart';
import '../models/emergency_hub_overview.dart';
import '../models/insurance_policy.dart';
import '../models/shutoff_detail.dart';
import '../models/shutoff_local.dart';
import '../models/shutoff_photo.dart';
import '../models/utility_shutoff.dart';
import '../repositories/emergency_repository.dart';
import 'emergency_cache_store.dart';
import 'emergency_connectivity.dart';
import 'emergency_photo_files.dart';
import 'emergency_sync_service.dart';
import 'offline_write_exception.dart';

/// [EmergencyRepository] that works without a connection.
///
/// Reads try the network ([_remote]) first; a success refreshes the cache and
/// the synced stamp, a failure (or being offline) answers from the cache.
/// Writes pass through only when online and throw [OfflineWriteException]
/// otherwise; a successful write is mirrored into the cache and triggers a
/// sync. Emergency data is read-only offline by design.
class CachedEmergencyRepository implements EmergencyRepository {
  CachedEmergencyRepository({
    required EmergencyRepository remote,
    required EmergencyCacheStore store,
    required EmergencyPhotoFiles files,
    required EmergencySyncService sync,
    required EmergencyConnectivity connectivity,
    Future<void>? ready,
    DateTime Function()? clock,
  })  : _remote = remote,
        _ready = ready ?? Future.value(),
        _store = store,
        _files = files,
        _sync = sync,
        _connectivity = connectivity,
        _clock = clock ?? DateTime.now;

  final EmergencyRepository _remote;

  /// Completes when the cache has been checked against the signed-in user.
  final Future<void> _ready;
  final EmergencyCacheStore _store;
  final EmergencyPhotoFiles _files;
  final EmergencySyncService _sync;
  final EmergencyConnectivity _connectivity;
  final DateTime Function() _clock;

  static const int _hubFavoriteLimit = 3;

  // ─── Plumbing ───────────────────────────────────────────────────────────────

  /// Network first, cache second. [remember] copies what the network returned
  /// into the cache; a cache failure never fails the read.
  Future<T> _read<T>({
    required Future<T> Function() network,
    required Future<T> Function() cached,
    Future<void> Function(T value)? remember,
  }) async {
    await _ready;
    if (await _connectivity.isOnline()) {
      try {
        final value = await network();
        await _quietly(() async {
          await remember?.call(value);
          await _store.setLastSyncedAt(_clock());
        });
        _sync.requestSync();
        return value;
      } on NoEmergencyPropertyException {
        rethrow;
      } catch (_) {
        if (await _store.lastSyncedAt() == null) rethrow;
        return cached();
      }
    }
    if (await _store.lastSyncedAt() == null) {
      throw const EmergencyCacheEmptyException();
    }
    return cached();
  }

  /// Runs a write online only, then mirrors it into the cache.
  Future<T> _write<T>(
    Future<T> Function() operation, {
    Future<void> Function(T result)? mirror,
  }) async {
    await _ready;
    if (!await _connectivity.isOnline()) throw const OfflineWriteException();
    final T result;
    try {
      result = await operation();
    } on SocketException {
      throw const OfflineWriteException();
    } on TimeoutException {
      throw const OfflineWriteException();
    }
    await _quietly(() async => mirror?.call(result));
    _sync.requestSync(force: true);
    return result;
  }

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // note: the cache is a copy; the next sync repairs it.
    }
  }

  /// `file://` URL per photo whose file is on the phone, keyed by photo id.
  Future<Map<String, String>> _localUrls(List<ShutoffPhoto> photos) async {
    final urls = <String, String>{};
    for (final p in photos) {
      final path = await _files.localPath(p.filePath);
      if (path != null) urls[p.id] = Uri.file(path).toString();
    }
    return urls;
  }

  // ─── Hub ────────────────────────────────────────────────────────────────────

  @override
  Future<EmergencyHubOverview> fetchHub() => _read(
        network: _remote.fetchHub,
        remember: (o) async {
          await _store.replaceShutoffs(o.shutoffs);
          await _store.replaceInsurance(o.policies);
          for (final c in o.favoriteContacts) {
            await _store.upsertContact(c);
          }
          final id = o.propertyId;
          if (id != null) {
            final known = await _store.property();
            await _store.saveProperty(id, known?.id == id ? known?.address : null);
          }
        },
        cached: _hubFromCache,
      ).then((o) async => o.copyWith(lastSyncedAt: await _store.lastSyncedAt()));

  Future<EmergencyHubOverview> _hubFromCache() async {
    final property = await _store.property();
    if (property == null) throw const NoEmergencyPropertyException();
    final shutoffs = await _store.shutoffs();
    final contacts = await _store.contacts();
    final favorites = contacts.where((c) => c.isFavorite).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final typeById = {for (final s in shutoffs) s.id: s.utilityType};
    final counts = <String, int>{};
    for (final l in await _store.locals()) {
      final type = typeById[l.shutoffId];
      if (type != null) counts[type] = (counts[type] ?? 0) + 1;
    }
    return EmergencyHubOverview(
      shutoffs: shutoffs,
      favoriteContacts: favorites.take(_hubFavoriteLimit).toList(),
      totalContactCount: contacts.length,
      policies: await _store.insurance(),
      lastSyncedAt: await _store.lastSyncedAt(),
      propertyId: property.id,
      localShutoffCounts: counts,
    );
  }

  @override
  Future<DateTime?> lastSyncedAt() async {
    await _ready;
    return _store.lastSyncedAt();
  }

  // ─── Shutoffs ───────────────────────────────────────────────────────────────

  @override
  Future<List<UtilityShutoff>> fetchShutoffs() => _read(
        network: _remote.fetchShutoffs,
        remember: _store.replaceShutoffs,
        cached: _store.shutoffs,
      );

  @override
  Future<ShutoffDetail?> fetchShutoffDetail(String utilityType) => _read(
        network: () => _remote.fetchShutoffDetail(utilityType),
        remember: (d) async {
          if (d == null) return;
          await _store.upsertShutoff(d.shutoff);
          await _store.replaceLocals(d.shutoff.id, d.locals);
          await _store.replacePhotos(d.shutoff.id, d.photos);
          unawaited(_downloadMissing(d));
        },
        cached: () async {
          final shutoff = await _store.shutoffOfType(utilityType);
          if (shutoff == null) return null;
          final photos = await _store.photos(shutoffId: shutoff.id);
          return ShutoffDetail(
            shutoff: shutoff,
            locals: await _store.locals(shutoffId: shutoff.id),
            photos: photos,
            photoUrls: await _localUrls(photos),
          );
        },
      );

  Future<void> _downloadMissing(ShutoffDetail detail) async {
    for (final p in detail.photos) {
      final url = detail.photoUrls[p.id];
      if (url == null || await _files.localPath(p.filePath) != null) continue;
      await _files.download(p.filePath, url);
    }
  }

  @override
  Future<UtilityShutoff> saveShutoff(Map<String, dynamic> data) => _write(
        () => _remote.saveShutoff(data),
        mirror: _store.upsertShutoff,
      );

  @override
  Future<UtilityShutoff> markReady(String shutoffId) => _write(
        () => _remote.markReady(shutoffId),
        mirror: _store.upsertShutoff,
      );

  // ─── Local shutoffs ─────────────────────────────────────────────────────────

  @override
  Future<ShutoffLocal> addLocalShutoff({
    required String shutoffId,
    required String label,
    required String locationDescription,
    String? handleType,
    String? turnDirection,
    String? notes,
  }) =>
      _write(
        () => _remote.addLocalShutoff(
          shutoffId: shutoffId,
          label: label,
          locationDescription: locationDescription,
          handleType: handleType,
          turnDirection: turnDirection,
          notes: notes,
        ),
        mirror: _store.upsertLocal,
      );

  @override
  Future<ShutoffLocal> updateLocalShutoff(
    String localId,
    Map<String, dynamic> data,
  ) =>
      _write(
        () => _remote.updateLocalShutoff(localId, data),
        mirror: _store.upsertLocal,
      );

  @override
  Future<void> deleteLocalShutoff(String localId) => _write(
        () => _remote.deleteLocalShutoff(localId),
        mirror: (_) async {
          for (final p in await _store.deleteLocal(localId)) {
            await _files.delete(p.filePath);
          }
        },
      );

  // ─── Photos ─────────────────────────────────────────────────────────────────

  @override
  Future<ShutoffPhoto> addPhoto({
    required String shutoffId,
    String? localId,
    required String photoType,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
    String? caption,
  }) =>
      _write(
        () => _remote.addPhoto(
          shutoffId: shutoffId,
          localId: localId,
          photoType: photoType,
          bytes: bytes,
          contentType: contentType,
          caption: caption,
        ),
        mirror: (p) async {
          await _store.upsertPhoto(p);
          await _files.save(p.filePath, bytes);
        },
      );

  @override
  Future<void> removePhoto(String photoId) => _write(
        () => _remote.removePhoto(photoId),
        mirror: (_) async {
          final removed = await _store.deletePhoto(photoId);
          if (removed != null) await _files.delete(removed.filePath);
        },
      );

  @override
  Future<Map<String, String>> signPhotoUrls(List<ShutoffPhoto> photos) async {
    await _ready;
    if (await _connectivity.isOnline()) {
      try {
        return await _remote.signPhotoUrls(photos);
      } catch (_) {
        // falls through to the files on the phone
      }
    }
    return _localUrls(photos);
  }

  // ─── Contacts ───────────────────────────────────────────────────────────────

  static int _byPinThenName(EmergencyContact a, EmergencyContact b) {
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    return a.name.compareTo(b.name);
  }

  @override
  Future<List<EmergencyContact>> fetchContacts() => _read(
        network: _remote.fetchContacts,
        remember: _store.replaceContacts,
        cached: () async {
          final all = await _store.contacts();
          return all
            ..sort((a, b) {
              if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
              final byCategory = a.category.compareTo(b.category);
              return byCategory != 0 ? byCategory : a.name.compareTo(b.name);
            });
        },
      );

  @override
  Future<EmergencyContact?> getContact(String contactId) => _read(
        network: () => _remote.getContact(contactId),
        remember: (c) async {
          if (c != null) await _store.upsertContact(c);
        },
        cached: () => _store.contact(contactId),
      );

  @override
  Future<EmergencyContact> addContact(Map<String, dynamic> data) =>
      _write(() => _remote.addContact(data), mirror: _store.upsertContact);

  @override
  Future<EmergencyContact> updateContact(
    String contactId,
    Map<String, dynamic> data,
  ) =>
      _write(
        () => _remote.updateContact(contactId, data),
        mirror: _store.upsertContact,
      );

  @override
  Future<void> deleteContact(String contactId) => _write(
        () => _remote.deleteContact(contactId),
        mirror: (_) => _store.deleteContact(contactId),
      );

  @override
  Future<EmergencyContact> setFavorite(String contactId, bool isFavorite) =>
      _write(
        () => _remote.setFavorite(contactId, isFavorite),
        mirror: _store.upsertContact,
      );

  @override
  Future<List<EmergencyContact>> getContactsForPicker() => _read(
        network: _remote.getContactsForPicker,
        cached: () async => (await _store.contacts())..sort(_byPinThenName),
      );

  // ─── Insurance ──────────────────────────────────────────────────────────────

  @override
  Future<List<InsurancePolicy>> fetchInsurance() => _read(
        network: _remote.fetchInsurance,
        remember: _store.replaceInsurance,
        cached: _store.insurance,
      );

  @override
  Future<InsurancePolicy> addInsurance(Map<String, dynamic> data) =>
      _write(() => _remote.addInsurance(data), mirror: _store.upsertInsurance);

  @override
  Future<InsurancePolicy> updateInsurance(
    String policyId,
    Map<String, dynamic> data,
  ) =>
      _write(
        () => _remote.updateInsurance(policyId, data),
        mirror: _store.upsertInsurance,
      );

  @override
  Future<void> softDeleteInsurance(String policyId) => _write(
        () => _remote.softDeleteInsurance(policyId),
        mirror: (_) => _store.deleteInsurance(policyId),
      );

  /// The row is not in the cache any more; the forced sync after the write
  /// brings it back.
  @override
  Future<void> restoreInsurance(String policyId) =>
      _write(() => _remote.restoreInsurance(policyId));
}
