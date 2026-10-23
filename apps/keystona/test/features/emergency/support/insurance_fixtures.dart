import 'dart:async';
import 'dart:typed_data';

import 'package:keystona/features/emergency/cache/emergency_bundle.dart';
import 'package:keystona/features/emergency/cache/emergency_connectivity.dart';
import 'package:keystona/features/emergency/cache/emergency_photo_files.dart';
import 'package:keystona/features/emergency/cache/emergency_sync_source.dart';
import 'package:keystona/features/emergency/models/insurance_policy.dart';

final DateTime kNow = DateTime(2026, 10, 5);

/// [days] calendar days after [from], as a DATE (`YYYY-MM-DD`). Calendar
/// arithmetic, not `Duration`, so a daylight-saving change cannot shift it.
String _calendarDay(DateTime from, int days) => DateTime(
  from.year,
  from.month,
  from.day + days,
).toIso8601String().split('T')[0];

/// A policy renewing [daysFromNow] days after [kNow] (null = no date).
InsurancePolicy policy({
  String id = 'p1',
  String type = 'homeowners',
  String carrier = 'Statewide Mutual',
  String? number = 'HO-4471-882',
  double? coverage = 385000,
  double? deductible = 2500,
  double? premium = 1680,
  String frequency = 'yearly',
  double? wind,
  String? claims = '800-555-0123',
  String? linkedDocumentId,
  int? daysFromNow = 8,
  DateTime? deletedAt,
  DateTime? base,
}) => InsurancePolicy.fromJson({
  'id': id,
  'property_id': 'property-1',
  'user_id': 'user-1',
  'policy_type': type,
  'carrier': carrier,
  'policy_number': number,
  'coverage_amount': coverage,
  'deductible': deductible,
  'premium_annual': premium,
  'premium_frequency': frequency,
  'wind_deductible_pct': wind,
  'claims_phone': claims,
  'linked_document_id': linkedDocumentId,
  'expiration_date': daysFromNow == null
      ? null
      : _calendarDay(base ?? kNow, daysFromNow),
  'created_at': kNow.toIso8601String(),
  'updated_at': kNow.toIso8601String(),
  'deleted_at': deletedAt?.toIso8601String(),
});

/// Controllable connectivity.
class FakeConnectivity implements EmergencyConnectivity {
  FakeConnectivity({this.online = true});

  bool online;
  final _changes = StreamController<bool>.broadcast();

  void set(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get changes => _changes.stream;
}

/// Photo files in memory.
class MemoryPhotoFiles implements EmergencyPhotoFiles {
  final Map<String, Uint8List> saved = {};

  @override
  Future<String?> localPath(String filePath) async =>
      saved.containsKey(filePath) ? '/photos/$filePath' : null;

  @override
  Future<void> save(String filePath, Uint8List bytes) async =>
      saved[filePath] = bytes;

  @override
  Future<bool> download(String filePath, String url) async {
    saved[filePath] = Uint8List(1);
    return true;
  }

  @override
  Future<void> delete(String filePath) async => saved.remove(filePath);

  @override
  Future<void> retainOnly(Set<String> keep) async =>
      saved.removeWhere((k, _) => !keep.contains(k));
}

/// Returns [bundle], or throws when [fail] is set.
class FakeSyncSource implements EmergencySyncSource {
  FakeSyncSource(this.bundle);

  EmergencyBundle bundle;
  bool fail = false;
  int calls = 0;

  @override
  Future<EmergencyBundle> fetch() async {
    calls++;
    if (fail) throw Exception('offline');
    return bundle;
  }
}
