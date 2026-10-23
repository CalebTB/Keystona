import 'emergency_contact.dart';
import 'insurance_policy.dart';
import 'utility_shutoff.dart';

/// Composite overview for the Emergency Hub.
///
/// Plain value object (no JSON): the offline cache stores the rows it is
/// built from. Everything the Hub draws is here, so it renders from cache.
class EmergencyHubOverview {
  const EmergencyHubOverview({
    required this.shutoffs,
    required this.favoriteContacts,
    required this.totalContactCount,
    required this.policies,
    this.lastSyncedAt,
    this.propertyId,
    this.localShutoffCounts = const {},
  });

  /// All utility shutoff records for this property (0-3 rows).
  final List<UtilityShutoff> shutoffs;

  /// Pinned contacts (up to 3) shown on the hub.
  final List<EmergencyContact> favoriteContacts;

  /// Total contact count for the "See all" label.
  final int totalContactCount;

  /// All active insurance policies.
  final List<InsurancePolicy> policies;

  /// When the data was last pulled from the server (set by the cache layer).
  final DateTime? lastSyncedAt;

  /// Cached so the Hub opens without a property fetch.
  final String? propertyId;

  /// utility_type -> number of local shutoffs ("+3 LOCAL").
  final Map<String, int> localShutoffCounts;

  UtilityShutoff? shutoffFor(String type) =>
      shutoffs.where((s) => s.utilityType == type).firstOrNull;

  int localCountFor(String type) => localShutoffCounts[type] ?? 0;

  EmergencyHubOverview copyWith({DateTime? lastSyncedAt}) =>
      EmergencyHubOverview(
        shutoffs: shutoffs,
        favoriteContacts: favoriteContacts,
        totalContactCount: totalContactCount,
        policies: policies,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        propertyId: propertyId,
        localShutoffCounts: localShutoffCounts,
      );
}
