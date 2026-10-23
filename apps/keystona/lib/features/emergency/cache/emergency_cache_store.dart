import 'dart:convert';

import 'package:drift/drift.dart';

import '../models/emergency_contact.dart';
import '../models/insurance_policy.dart';
import '../models/shutoff_local.dart';
import '../models/shutoff_photo.dart';
import '../models/utility_shutoff.dart';
import 'emergency_bundle.dart';
import 'emergency_database.dart';

/// Typed access to the on-device Emergency cache. Plain Dart over drift: no
/// network, no Flutter. Each `replace*` swaps a whole set in one transaction;
/// `upsert*` and `delete*` mirror a single write.
class EmergencyCacheStore {
  EmergencyCacheStore(this._db);

  final EmergencyDatabase _db;

  static const String _ownerKey = 'owner_user_id';
  static const String _syncedKey = 'last_synced_at';

  Future<void> close() => _db.close();

  // ─── Meta ───────────────────────────────────────────────────────────────────

  Future<String?> _meta(String key) async {
    final row = await (_db.select(_db.metaRows)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> _setMeta(String key, String value) => _db
      .into(_db.metaRows)
      .insertOnConflictUpdate(MetaRowsCompanion.insert(key: key, value: value));

  /// The persisted "synced N min ago" stamp; null before the first sync.
  Future<DateTime?> lastSyncedAt() async {
    final raw = await _meta(_syncedKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastSyncedAt(DateTime at) =>
      _setMeta(_syncedKey, at.toUtc().toIso8601String());

  /// Empties the cache when it belongs to another user (or signed out), then
  /// records [userId] as the owner.
  Future<void> ensureOwner(String? userId) async {
    final owner = await _meta(_ownerKey);
    if (owner == userId) return;
    await clear();
    if (userId != null) await _setMeta(_ownerKey, userId);
  }

  Future<void> clear() => _db.transaction(() async {
        for (final table in _db.allTables) {
          await _db.delete(table).go();
        }
      });

  // ─── Property ───────────────────────────────────────────────────────────────

  Future<({String id, String? address})?> property() async {
    final row = await _db.select(_db.propertyRows).getSingleOrNull();
    return row == null ? null : (id: row.id, address: row.address);
  }

  Future<void> saveProperty(String id, String? address) =>
      _db.transaction(() async {
        await _db.delete(_db.propertyRows).go();
        await _db.into(_db.propertyRows).insert(
              PropertyRowsCompanion.insert(id: id, address: Value(address)),
            );
      });

  // ─── Shutoffs ───────────────────────────────────────────────────────────────

  Future<List<UtilityShutoff>> shutoffs() async {
    final rows = await (_db.select(_db.shutoffRows)
          ..orderBy([(t) => OrderingTerm.asc(t.utilityType)]))
        .get();
    return [for (final r in rows) UtilityShutoff.fromJson(_decode(r.payload))];
  }

  Future<UtilityShutoff?> shutoffOfType(String utilityType) async {
    final row = await (_db.select(_db.shutoffRows)
          ..where((t) => t.utilityType.equals(utilityType)))
        .getSingleOrNull();
    return row == null ? null : UtilityShutoff.fromJson(_decode(row.payload));
  }

  Future<void> replaceShutoffs(List<UtilityShutoff> items) =>
      _db.transaction(() async {
        await _db.delete(_db.shutoffRows).go();
        for (final s in items) {
          await _putShutoff(s);
        }
      });

  Future<void> upsertShutoff(UtilityShutoff s) => _putShutoff(s);

  Future<void> _putShutoff(UtilityShutoff s) =>
      _db.into(_db.shutoffRows).insertOnConflictUpdate(
            ShutoffRowsCompanion.insert(
              id: s.id,
              utilityType: s.utilityType,
              payload: _encode(s.toJson()),
            ),
          );

  // ─── Local shutoffs ─────────────────────────────────────────────────────────

  Future<List<ShutoffLocal>> locals({String? shutoffId}) async {
    final query = _db.select(_db.localShutoffRows);
    if (shutoffId != null) query.where((t) => t.shutoffId.equals(shutoffId));
    final rows = await query.get();
    return [for (final r in rows) ShutoffLocal.fromJson(_decode(r.payload))]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> replaceLocals(String shutoffId, List<ShutoffLocal> items) =>
      _db.transaction(() async {
        await (_db.delete(_db.localShutoffRows)
              ..where((t) => t.shutoffId.equals(shutoffId)))
            .go();
        for (final l in items) {
          await upsertLocal(l);
        }
      });

  Future<void> upsertLocal(ShutoffLocal l) =>
      _db.into(_db.localShutoffRows).insertOnConflictUpdate(
            LocalShutoffRowsCompanion.insert(
              id: l.id,
              shutoffId: l.shutoffId,
              payload: _encode(l.toJson()),
            ),
          );

  /// Deletes the local shutoff and its photo rows; returns the removed photos
  /// so the caller can delete their files.
  Future<List<ShutoffPhoto>> deleteLocal(String localId) =>
      _db.transaction(() async {
        final removed = await photos(localId: localId);
        await (_db.delete(_db.photoRows)
              ..where((t) => t.localId.equals(localId)))
            .go();
        await (_db.delete(_db.localShutoffRows)
              ..where((t) => t.id.equals(localId)))
            .go();
        return removed;
      });

  // ─── Photos ─────────────────────────────────────────────────────────────────

  Future<List<ShutoffPhoto>> photos({String? shutoffId, String? localId}) async {
    final query = _db.select(_db.photoRows);
    if (shutoffId != null) query.where((t) => t.shutoffId.equals(shutoffId));
    if (localId != null) query.where((t) => t.localId.equals(localId));
    final rows = await query.get();
    return [for (final r in rows) ShutoffPhoto.fromJson(_decode(r.payload))]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> replacePhotos(String shutoffId, List<ShutoffPhoto> items) =>
      _db.transaction(() async {
        await (_db.delete(_db.photoRows)
              ..where((t) => t.shutoffId.equals(shutoffId)))
            .go();
        for (final p in items) {
          await upsertPhoto(p);
        }
      });

  Future<void> upsertPhoto(ShutoffPhoto p) =>
      _db.into(_db.photoRows).insertOnConflictUpdate(
            PhotoRowsCompanion.insert(
              id: p.id,
              shutoffId: p.shutoffId,
              localId: Value(p.localId),
              filePath: p.filePath,
              payload: _encode(p.toJson()),
            ),
          );

  /// Deletes the row; returns it (to delete its file) or null when unknown.
  Future<ShutoffPhoto?> deletePhoto(String photoId) async {
    final row = await (_db.select(_db.photoRows)
          ..where((t) => t.id.equals(photoId)))
        .getSingleOrNull();
    if (row == null) return null;
    await (_db.delete(_db.photoRows)..where((t) => t.id.equals(photoId))).go();
    return ShutoffPhoto.fromJson(_decode(row.payload));
  }

  // ─── Contacts ───────────────────────────────────────────────────────────────

  Future<List<EmergencyContact>> contacts() async {
    final rows = await _db.select(_db.contactRows).get();
    return [for (final r in rows) EmergencyContact.fromJson(_decode(r.payload))];
  }

  Future<EmergencyContact?> contact(String id) async {
    final row = await (_db.select(_db.contactRows)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : EmergencyContact.fromJson(_decode(row.payload));
  }

  Future<void> replaceContacts(List<EmergencyContact> items) =>
      _db.transaction(() async {
        await _db.delete(_db.contactRows).go();
        for (final c in items) {
          await upsertContact(c);
        }
      });

  Future<void> upsertContact(EmergencyContact c) =>
      _db.into(_db.contactRows).insertOnConflictUpdate(
            ContactRowsCompanion.insert(id: c.id, payload: _encode(c.toJson())),
          );

  Future<void> deleteContact(String id) =>
      (_db.delete(_db.contactRows)..where((t) => t.id.equals(id))).go();

  // ─── Insurance ──────────────────────────────────────────────────────────────

  Future<List<InsurancePolicy>> insurance() async {
    final rows = await _db.select(_db.insuranceRows).get();
    return [
      for (final r in rows) InsurancePolicy.fromJson(_decode(r.payload)),
    ].where((p) => p.deletedAt == null).toList()
      ..sort((a, b) => a.policyType.compareTo(b.policyType));
  }

  Future<void> replaceInsurance(List<InsurancePolicy> items) =>
      _db.transaction(() async {
        await _db.delete(_db.insuranceRows).go();
        for (final p in items) {
          await upsertInsurance(p);
        }
      });

  Future<void> upsertInsurance(InsurancePolicy p) =>
      _db.into(_db.insuranceRows).insertOnConflictUpdate(
            InsuranceRowsCompanion.insert(
              id: p.id,
              payload: _encode(p.toJson()),
            ),
          );

  Future<void> deleteInsurance(String id) =>
      (_db.delete(_db.insuranceRows)..where((t) => t.id.equals(id))).go();

  // ─── Whole bundle ───────────────────────────────────────────────────────────

  /// Replaces everything with [bundle] and stamps the sync time, atomically.
  Future<void> applyBundle(EmergencyBundle bundle) => _db.transaction(() async {
        await _db.delete(_db.propertyRows).go();
        final propertyId = bundle.propertyId;
        if (propertyId != null) {
          await _db.into(_db.propertyRows).insert(
                PropertyRowsCompanion.insert(
                  id: propertyId,
                  address: Value(bundle.address),
                ),
              );
        }
        await _db.delete(_db.shutoffRows).go();
        await _db.delete(_db.localShutoffRows).go();
        await _db.delete(_db.photoRows).go();
        for (final s in bundle.shutoffs) {
          await _putShutoff(s);
        }
        for (final l in bundle.locals) {
          await upsertLocal(l);
        }
        for (final p in bundle.photos) {
          await upsertPhoto(p);
        }
        await replaceContacts(bundle.contacts);
        await replaceInsurance(bundle.insurance);
        await setLastSyncedAt(bundle.syncedAt);
      });

  // ─── JSON ───────────────────────────────────────────────────────────────────

  static String _encode(Map<String, dynamic> json) => jsonEncode(json);

  static Map<String, dynamic> _decode(String payload) =>
      jsonDecode(payload) as Map<String, dynamic>;
}
