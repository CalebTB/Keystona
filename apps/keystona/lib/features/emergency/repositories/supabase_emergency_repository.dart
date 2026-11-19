import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../subscription/models/free_limits.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_hub_overview.dart';
import '../models/insurance_policy.dart';
import '../models/shutoff_detail.dart';
import '../models/shutoff_local.dart';
import '../models/shutoff_photo.dart';
import '../models/utility_shutoff.dart';
import 'emergency_columns.dart';
import 'emergency_repository.dart';

/// Online implementation on Supabase. RLS is the auth layer; every query
/// still filters by `property_id` first.
class SupabaseEmergencyRepository implements EmergencyRepository {
  SupabaseEmergencyRepository(this._client);

  static const photoBucket = 'emergency-photos';
  static const _signedUrlSeconds = 3600;

  final SupabaseClient _client;
  DateTime? _lastSyncedAt;
  String? _propertyUserId;
  String? _propertyId;

  String _userId() {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');
    return user.id;
  }

  Future<String?> _propertyIdOrNull() async {
    final userId = _userId();
    if (_propertyUserId == userId && _propertyId != null) return _propertyId;
    final row = await _client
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

  Future<String> _propertyIdOrThrow() async =>
      await _propertyIdOrNull() ?? (throw const NoEmergencyPropertyException());

  List<Map<String, dynamic>> _rows(Object? data) =>
      (data as List<dynamic>).cast<Map<String, dynamic>>();

  // ── Hub ───────────────────────────────────────────────────────────────────

  @override
  Future<EmergencyHubOverview> fetchHub() async {
    final propertyId = await _propertyIdOrThrow();
    final results = await Future.wait([
      _client
          .from('utility_shutoffs')
          .select(EmergencyColumns.shutoff)
          .eq('property_id', propertyId)
          .order('utility_type'),
      _client
          .from('emergency_contacts')
          .select(EmergencyColumns.contact)
          .eq('property_id', propertyId)
          .eq('is_favorite', true)
          .order('name')
          .limit(3),
      _client
          .from('emergency_contacts')
          .select('id')
          .eq('property_id', propertyId),
      _client
          .from('insurance_info')
          .select(EmergencyColumns.insurance)
          .eq('property_id', propertyId)
          .isFilter('deleted_at', null)
          .order('policy_type'),
      _client
          .from('shutoff_local')
          .select('id, shutoff_id')
          .eq('property_id', propertyId),
    ]);

    final shutoffs = _rows(results[0]).map(UtilityShutoff.fromJson).toList();
    final typeById = {for (final s in shutoffs) s.id: s.utilityType};
    final counts = <String, int>{};
    for (final row in _rows(results[4])) {
      final type = typeById[row['shutoff_id']];
      if (type != null) counts[type] = (counts[type] ?? 0) + 1;
    }

    final now = DateTime.now();
    _lastSyncedAt = now;
    return EmergencyHubOverview(
      shutoffs: shutoffs,
      favoriteContacts:
          _rows(results[1]).map(EmergencyContact.fromJson).toList(),
      totalContactCount: _rows(results[2]).length,
      policies: _rows(results[3]).map(InsurancePolicy.fromJson).toList(),
      lastSyncedAt: now,
      propertyId: propertyId,
      localShutoffCounts: counts,
    );
  }

  @override
  Future<DateTime?> lastSyncedAt() async => _lastSyncedAt;

  // ── Shutoffs ──────────────────────────────────────────────────────────────

  @override
  Future<List<UtilityShutoff>> fetchShutoffs() async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = await _client
        .from('utility_shutoffs')
        .select(EmergencyColumns.shutoff)
        .eq('property_id', propertyId)
        .order('utility_type');
    return _rows(rows).map(UtilityShutoff.fromJson).toList();
  }

  @override
  Future<ShutoffDetail?> fetchShutoffDetail(String utilityType) async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return null;
    final row = await _client
        .from('utility_shutoffs')
        .select(EmergencyColumns.shutoff)
        .eq('property_id', propertyId)
        .eq('utility_type', utilityType)
        .maybeSingle();
    if (row == null) return null;
    final shutoff = UtilityShutoff.fromJson(row);

    final results = await Future.wait([
      _client
          .from('shutoff_local')
          .select(EmergencyColumns.local)
          .eq('shutoff_id', shutoff.id)
          .order('created_at'),
      _client
          .from('shutoff_photos')
          .select(EmergencyColumns.photo)
          .eq('shutoff_id', shutoff.id)
          .order('created_at'),
    ]);
    final photos = _rows(results[1]).map(ShutoffPhoto.fromJson).toList();
    _lastSyncedAt = DateTime.now();
    return ShutoffDetail(
      shutoff: shutoff,
      locals: _rows(results[0]).map(ShutoffLocal.fromJson).toList(),
      photos: photos,
      photoUrls: await signPhotoUrls(photos),
    );
  }

  @override
  Future<UtilityShutoff> saveShutoff(Map<String, dynamic> data) async {
    final userId = _userId();
    final propertyId = await _propertyIdOrThrow();
    final type = data['utility_type'] as String;

    final existing = await _client
        .from('utility_shutoffs')
        .select('id')
        .eq('property_id', propertyId)
        .eq('utility_type', type)
        .maybeSingle();

    final payload = <String, dynamic>{
      ...data,
      'property_id': propertyId,
      'user_id': userId,
    };
    final Map<String, dynamic> saved;
    if (existing == null) {
      saved = await _client
          .from('utility_shutoffs')
          .insert(payload)
          .select(EmergencyColumns.shutoff)
          .single();
    } else {
      saved = await _client
          .from('utility_shutoffs')
          .update(payload)
          .eq('id', existing['id'] as String)
          .select(EmergencyColumns.shutoff)
          .single();
    }
    return UtilityShutoff.fromJson(saved);
  }

  @override
  Future<UtilityShutoff> markReady(String shutoffId) async {
    final saved = await _client
        .from('utility_shutoffs')
        .update({
          'is_complete': true,
          'last_verified_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', shutoffId)
        .select(EmergencyColumns.shutoff)
        .single();
    return UtilityShutoff.fromJson(saved);
  }

  // ── Local shutoffs ────────────────────────────────────────────────────────

  @override
  Future<ShutoffLocal> addLocalShutoff({
    required String shutoffId,
    required String label,
    required String locationDescription,
    String? handleType,
    String? turnDirection,
    String? notes,
  }) async {
    final userId = _userId();
    final propertyId = await _propertyIdOrThrow();
    final row = await _client
        .from('shutoff_local')
        .insert({
          'shutoff_id': shutoffId,
          'property_id': propertyId,
          'user_id': userId,
          'label': label,
          'location_description': locationDescription,
          'handle_type': ?handleType,
          'turn_direction': ?turnDirection,
          'notes': ?notes,
        })
        .select(EmergencyColumns.local)
        .single();
    return ShutoffLocal.fromJson(row);
  }

  @override
  Future<ShutoffLocal> updateLocalShutoff(
    String localId,
    Map<String, dynamic> data,
  ) async {
    final row = await _client
        .from('shutoff_local')
        .update(data)
        .eq('id', localId)
        .select(EmergencyColumns.local)
        .single();
    return ShutoffLocal.fromJson(row);
  }

  @override
  Future<void> deleteLocalShutoff(String localId) async {
    final photoRows = await _client
        .from('shutoff_photos')
        .select('file_path, thumbnail_path')
        .eq('local_id', localId);
    await _client.from('shutoff_local').delete().eq('id', localId);
    await _removeFiles(_rows(photoRows));
  }

  // ── Photos ────────────────────────────────────────────────────────────────

  @override
  Future<ShutoffPhoto> addPhoto({
    required String shutoffId,
    String? localId,
    required String photoType,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
    String? caption,
  }) async {
    final userId = _userId();
    final ext = contentType == 'image/png' ? 'png' : 'jpg';
    final path = '$userId/$shutoffId/${const Uuid().v4()}.$ext';
    await _client.storage.from(photoBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType),
        );
    try {
      final row = await _client
          .from('shutoff_photos')
          .insert({
            'shutoff_id': shutoffId,
            'local_id': ?localId,
            'user_id': userId,
            'file_path': path,
            'photo_type': photoType,
            'caption': ?caption,
            'file_size_bytes': bytes.length,
          })
          .select(EmergencyColumns.photo)
          .single();
      return ShutoffPhoto.fromJson(row);
    } catch (_) {
      await _client.storage.from(photoBucket).remove([path]);
      rethrow;
    }
  }

  @override
  Future<void> removePhoto(String photoId) async {
    final row = await _client
        .from('shutoff_photos')
        .select('file_path, thumbnail_path')
        .eq('id', photoId)
        .maybeSingle();
    await _client.from('shutoff_photos').delete().eq('id', photoId);
    if (row != null) await _removeFiles([row]);
  }

  Future<void> _removeFiles(List<Map<String, dynamic>> rows) async {
    final paths = <String>[
      for (final r in rows) ...[
        r['file_path'] as String,
        if (r['thumbnail_path'] != null) r['thumbnail_path'] as String,
      ],
    ];
    if (paths.isEmpty) return;
    try {
      await _client.storage.from(photoBucket).remove(paths);
    } catch (_) {
      // note: orphaned files are harmless; the rows are already gone.
    }
  }

  @override
  Future<Map<String, String>> signPhotoUrls(List<ShutoffPhoto> photos) async {
    if (photos.isEmpty) return {};
    final signed = await _client.storage.from(photoBucket).createSignedUrls(
          [for (final p in photos) p.filePath],
          _signedUrlSeconds,
        );
    final byPath = {for (final s in signed) s.path: s.signedUrl};
    return {
      for (final p in photos)
        if (byPath[p.filePath] != null) p.id: byPath[p.filePath]!,
    };
  }

  // ── Contacts ──────────────────────────────────────────────────────────────

  @override
  Future<List<EmergencyContact>> fetchContacts() async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = await _client
        .from('emergency_contacts')
        .select(EmergencyColumns.contact)
        .eq('property_id', propertyId)
        .order('is_favorite', ascending: false)
        .order('category')
        .order('name');
    return _rows(rows).map(EmergencyContact.fromJson).toList();
  }

  @override
  Future<EmergencyContact?> getContact(String contactId) async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return null;
    final row = await _client
        .from('emergency_contacts')
        .select(EmergencyColumns.contact)
        .eq('property_id', propertyId)
        .eq('id', contactId)
        .maybeSingle();
    return row == null ? null : EmergencyContact.fromJson(row);
  }

  @override
  Future<EmergencyContact> addContact(Map<String, dynamic> data) async {
    final userId = _userId();
    final propertyId = await _propertyIdOrThrow();
    // The server's free-limit trigger (KL001) becomes a typed exception.
    final row = await FreeLimits.mapServerLimit(
      () => _client
          .from('emergency_contacts')
          .insert({...data, 'property_id': propertyId, 'user_id': userId})
          .select(EmergencyColumns.contact)
          .single(),
    );
    return EmergencyContact.fromJson(row);
  }

  @override
  Future<EmergencyContact> updateContact(
    String contactId,
    Map<String, dynamic> data,
  ) async {
    final row = await _client
        .from('emergency_contacts')
        .update(data)
        .eq('id', contactId)
        .eq('user_id', _userId())
        .select(EmergencyColumns.contact)
        .single();
    return EmergencyContact.fromJson(row);
  }

  @override
  Future<void> deleteContact(String contactId) async {
    await _client
        .from('emergency_contacts')
        .delete()
        .eq('id', contactId)
        .eq('user_id', _userId());
  }

  @override
  Future<EmergencyContact> setFavorite(String contactId, bool isFavorite) =>
      updateContact(contactId, {'is_favorite': isFavorite});

  @override
  Future<List<EmergencyContact>> getContactsForPicker() async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = await _client
        .from('emergency_contacts')
        .select(EmergencyColumns.contact)
        .eq('property_id', propertyId)
        .order('is_favorite', ascending: false)
        .order('name');
    return _rows(rows).map(EmergencyContact.fromJson).toList();
  }

  // ── Insurance ─────────────────────────────────────────────────────────────

  @override
  Future<List<InsurancePolicy>> fetchInsurance() async {
    final propertyId = await _propertyIdOrNull();
    if (propertyId == null) return [];
    final rows = await _client
        .from('insurance_info')
        .select(EmergencyColumns.insurance)
        .eq('property_id', propertyId)
        .isFilter('deleted_at', null)
        .order('policy_type');
    return _rows(rows).map(InsurancePolicy.fromJson).toList();
  }

  @override
  Future<InsurancePolicy> addInsurance(Map<String, dynamic> data) async {
    final userId = _userId();
    final propertyId = await _propertyIdOrThrow();
    final row = await _client
        .from('insurance_info')
        .insert({...data, 'property_id': propertyId, 'user_id': userId})
        .select(EmergencyColumns.insurance)
        .single();
    return InsurancePolicy.fromJson(row);
  }

  @override
  Future<InsurancePolicy> updateInsurance(
    String policyId,
    Map<String, dynamic> data,
  ) async {
    final row = await _client
        .from('insurance_info')
        .update(data)
        .eq('id', policyId)
        .eq('user_id', _userId())
        .select(EmergencyColumns.insurance)
        .single();
    return InsurancePolicy.fromJson(row);
  }

  @override
  Future<void> softDeleteInsurance(String policyId) async {
    await _client
        .from('insurance_info')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', policyId)
        .eq('user_id', _userId());
  }

  @override
  Future<void> restoreInsurance(String policyId) async {
    await _client
        .from('insurance_info')
        .update({'deleted_at': null})
        .eq('id', policyId)
        .eq('user_id', _userId());
  }
}
