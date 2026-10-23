import '../models/emergency_contact.dart';
import '../models/insurance_policy.dart';
import '../models/shutoff_local.dart';
import '../models/shutoff_photo.dart';
import '../models/utility_shutoff.dart';

/// The payload of the `emergency-hub-sync` Edge Function, parsed.
///
/// ```
/// { synced_at, property: {id, address_line1} | null, shutoffs, local_shutoffs,
///   photos: [{...photo columns, signed_url}], contacts, insurance }
/// ```
class EmergencyBundle {
  const EmergencyBundle({
    required this.syncedAt,
    this.propertyId,
    this.address,
    this.shutoffs = const [],
    this.locals = const [],
    this.photos = const [],
    this.photoUrlsByPath = const {},
    this.contacts = const [],
    this.insurance = const [],
  });

  factory EmergencyBundle.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) => [
          for (final row in (json[key] as List<dynamic>? ?? const []))
            parse(Map<String, dynamic>.from(row as Map)),
        ];

    final photoRows = (json['photos'] as List<dynamic>? ?? const [])
        .map((r) => Map<String, dynamic>.from(r as Map))
        .toList();
    final property = json['property'] as Map?;
    return EmergencyBundle(
      syncedAt: DateTime.parse(json['synced_at'] as String),
      propertyId: property?['id'] as String?,
      address: property?['address_line1'] as String?,
      shutoffs: list('shutoffs', UtilityShutoff.fromJson),
      locals: list('local_shutoffs', ShutoffLocal.fromJson),
      photos: photoRows.map(ShutoffPhoto.fromJson).toList(),
      photoUrlsByPath: {
        for (final r in photoRows)
          if (r['signed_url'] is String) r['file_path'] as String: r['signed_url'] as String,
      },
      contacts: list('contacts', EmergencyContact.fromJson),
      insurance: list('insurance', InsurancePolicy.fromJson),
    );
  }

  final DateTime syncedAt;

  /// Null when the user has no property.
  final String? propertyId;
  final String? address;
  final List<UtilityShutoff> shutoffs;
  final List<ShutoffLocal> locals;
  final List<ShutoffPhoto> photos;

  /// Signed URL per photo `file_path` (valid about one hour).
  final Map<String, String> photoUrlsByPath;
  final List<EmergencyContact> contacts;
  final List<InsurancePolicy> insurance;
}
