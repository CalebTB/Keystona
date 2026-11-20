import 'dart:typed_data';

import 'package:keystona/features/emergency/models/emergency_contact.dart';
import 'package:keystona/features/emergency/models/emergency_hub_overview.dart';
import 'package:keystona/features/emergency/models/insurance_policy.dart';
import 'package:keystona/features/emergency/models/shutoff_detail.dart';
import 'package:keystona/features/emergency/models/shutoff_local.dart';
import 'package:keystona/features/emergency/models/shutoff_photo.dart';
import 'package:keystona/features/emergency/models/utility_shutoff.dart';
import 'package:keystona/features/emergency/repositories/emergency_repository.dart';

/// In-memory [EmergencyRepository] for tests. Seed the public lists, then read
/// them back to assert on writes. Set [failWith] to make every call throw.
class FakeEmergencyRepository implements EmergencyRepository {
  FakeEmergencyRepository({
    List<UtilityShutoff>? shutoffs,
    List<ShutoffLocal>? locals,
    List<ShutoffPhoto>? photos,
    List<EmergencyContact>? contacts,
    List<InsurancePolicy>? policies,
    this.hasProperty = true,
    this.synced,
  })  : shutoffs = shutoffs ?? [],
        locals = locals ?? [],
        photos = photos ?? [],
        contacts = contacts ?? [],
        policies = policies ?? [];

  final List<UtilityShutoff> shutoffs;
  final List<ShutoffLocal> locals;
  final List<ShutoffPhoto> photos;
  final List<EmergencyContact> contacts;

  /// Includes soft-deleted rows (`deletedAt != null`).
  final List<InsurancePolicy> policies;

  bool hasProperty;
  DateTime? synced;
  Object? failWith;

  /// Contacts hired on a project: deleting one throws
  /// [ContactInUseException], as the database's RESTRICT foreign key does.
  final Set<String> inUseContactIds = {};
  int _seq = 0;

  static const fakeUserId = 'user-1';
  static const fakePropertyId = 'property-1';

  String _id(String prefix) => '$prefix-${++_seq}';

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  List<InsurancePolicy> get _activePolicies =>
      policies.where((p) => p.deletedAt == null).toList();

  @override
  Future<EmergencyHubOverview> fetchHub() async {
    _check();
    if (!hasProperty) throw const NoEmergencyPropertyException();
    final counts = <String, int>{};
    for (final l in locals) {
      final type = shutoffs
          .where((s) => s.id == l.shutoffId)
          .map((s) => s.utilityType)
          .firstOrNull;
      if (type != null) counts[type] = (counts[type] ?? 0) + 1;
    }
    return EmergencyHubOverview(
      shutoffs: List.of(shutoffs),
      favoriteContacts:
          contacts.where((c) => c.isFavorite).take(3).toList(),
      totalContactCount: contacts.length,
      policies: _activePolicies,
      lastSyncedAt: synced,
      propertyId: fakePropertyId,
      localShutoffCounts: counts,
    );
  }

  @override
  Future<DateTime?> lastSyncedAt() async => synced;

  @override
  Future<List<UtilityShutoff>> fetchShutoffs() async {
    _check();
    return List.of(shutoffs);
  }

  @override
  Future<ShutoffDetail?> fetchShutoffDetail(String utilityType) async {
    _check();
    final shutoff =
        shutoffs.where((s) => s.utilityType == utilityType).firstOrNull;
    if (shutoff == null) return null;
    final ps = photos.where((p) => p.shutoffId == shutoff.id).toList();
    return ShutoffDetail(
      shutoff: shutoff,
      locals: locals.where((l) => l.shutoffId == shutoff.id).toList(),
      photos: ps,
      photoUrls: await signPhotoUrls(ps),
    );
  }

  @override
  Future<UtilityShutoff> saveShutoff(Map<String, dynamic> data) async {
    _check();
    final type = data['utility_type'] as String;
    final now = DateTime.now();
    final index = shutoffs.indexWhere((s) => s.utilityType == type);
    final base = index >= 0
        ? shutoffs[index].toJson()
        : <String, dynamic>{
            'id': _id('shutoff'),
            'property_id': fakePropertyId,
            'user_id': fakeUserId,
            'utility_type': type,
            'location_description': '',
            'is_complete': false,
            'created_at': now.toIso8601String(),
          };
    final saved = UtilityShutoff.fromJson({
      ...base,
      ...data,
      'updated_at': now.toIso8601String(),
    });
    if (index >= 0) {
      shutoffs[index] = saved;
    } else {
      shutoffs.add(saved);
    }
    return saved;
  }

  @override
  Future<UtilityShutoff> markReady(String shutoffId) async {
    _check();
    final index = shutoffs.indexWhere((s) => s.id == shutoffId);
    final updated = shutoffs[index]
        .copyWith(isComplete: true, lastVerifiedAt: DateTime.now());
    shutoffs[index] = updated;
    return updated;
  }

  @override
  Future<ShutoffLocal> addLocalShutoff({
    required String shutoffId,
    required String label,
    required String locationDescription,
    String? handleType,
    String? turnDirection,
    String? notes,
  }) async {
    _check();
    final now = DateTime.now();
    final local = ShutoffLocal(
      id: _id('local'),
      shutoffId: shutoffId,
      propertyId: fakePropertyId,
      userId: fakeUserId,
      label: label,
      locationDescription: locationDescription,
      handleType: handleType,
      turnDirection: turnDirection,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
    locals.add(local);
    return local;
  }

  @override
  Future<ShutoffLocal> updateLocalShutoff(
    String localId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final index = locals.indexWhere((l) => l.id == localId);
    final updated = ShutoffLocal.fromJson({
      ...locals[index].toJson(),
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    });
    locals[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteLocalShutoff(String localId) async {
    _check();
    locals.removeWhere((l) => l.id == localId);
    photos.removeWhere((p) => p.localId == localId);
  }

  @override
  Future<ShutoffPhoto> addPhoto({
    required String shutoffId,
    String? localId,
    required String photoType,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
    String? caption,
  }) async {
    _check();
    final id = _id('photo');
    final photo = ShutoffPhoto(
      id: id,
      shutoffId: shutoffId,
      localId: localId,
      userId: fakeUserId,
      filePath: '$fakeUserId/$shutoffId/$id.jpg',
      photoType: photoType,
      caption: caption,
      fileSizeBytes: bytes.length,
      createdAt: DateTime.now(),
    );
    photos.add(photo);
    return photo;
  }

  @override
  Future<void> removePhoto(String photoId) async {
    _check();
    photos.removeWhere((p) => p.id == photoId);
  }

  @override
  Future<Map<String, String>> signPhotoUrls(List<ShutoffPhoto> photos) async =>
      {for (final p in photos) p.id: 'https://fake.test/${p.filePath}'};

  @override
  Future<List<EmergencyContact>> fetchContacts() async {
    _check();
    return List.of(contacts);
  }

  @override
  Future<EmergencyContact?> getContact(String contactId) async {
    _check();
    return contacts.where((c) => c.id == contactId).firstOrNull;
  }

  @override
  Future<EmergencyContact> addContact(Map<String, dynamic> data) async {
    _check();
    final now = DateTime.now().toIso8601String();
    final contact = EmergencyContact.fromJson({
      'is_24x7': false,
      'is_favorite': false,
      ...data,
      'id': _id('contact'),
      'property_id': fakePropertyId,
      'user_id': fakeUserId,
      'created_at': now,
      'updated_at': now,
    });
    contacts.add(contact);
    return contact;
  }

  @override
  Future<EmergencyContact> updateContact(
    String contactId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final index = contacts.indexWhere((c) => c.id == contactId);
    final updated = EmergencyContact.fromJson({
      ...contacts[index].toJson(),
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    });
    contacts[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteContact(String contactId) async {
    _check();
    if (inUseContactIds.contains(contactId)) {
      throw const ContactInUseException();
    }
    contacts.removeWhere((c) => c.id == contactId);
  }

  @override
  Future<EmergencyContact> setFavorite(String contactId, bool isFavorite) =>
      updateContact(contactId, {'is_favorite': isFavorite});

  @override
  Future<List<EmergencyContact>> getContactsForPicker() async {
    _check();
    final sorted = List.of(contacts)
      ..sort((a, b) {
        if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
        return a.name.compareTo(b.name);
      });
    return sorted;
  }

  @override
  Future<List<InsurancePolicy>> fetchInsurance() async {
    _check();
    return _activePolicies;
  }

  @override
  Future<InsurancePolicy> addInsurance(Map<String, dynamic> data) async {
    _check();
    final now = DateTime.now().toIso8601String();
    final policy = InsurancePolicy.fromJson({
      ...data,
      'id': _id('policy'),
      'property_id': fakePropertyId,
      'user_id': fakeUserId,
      'created_at': now,
      'updated_at': now,
    });
    policies.add(policy);
    return policy;
  }

  @override
  Future<InsurancePolicy> updateInsurance(
    String policyId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final index = policies.indexWhere((p) => p.id == policyId);
    final updated = InsurancePolicy.fromJson({
      ...policies[index].toJson(),
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    });
    policies[index] = updated;
    return updated;
  }

  @override
  Future<void> softDeleteInsurance(String policyId) async {
    _check();
    final index = policies.indexWhere((p) => p.id == policyId);
    policies[index] = policies[index].copyWith(deletedAt: DateTime.now());
  }

  @override
  Future<void> restoreInsurance(String policyId) async {
    _check();
    final index = policies.indexWhere((p) => p.id == policyId);
    policies[index] = policies[index].copyWith(deletedAt: null);
  }
}
