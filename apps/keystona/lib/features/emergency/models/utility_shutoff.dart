import 'package:freezed_annotation/freezed_annotation.dart';

import 'breaker_entry.dart';

part 'utility_shutoff.freezed.dart';
part 'utility_shutoff.g.dart';

/// A single utility shutoff record (water, gas, or electrical).
///
/// Used by [EmergencyHubScreen] to show completion status on each card.
/// Full detail + mutation implemented by [#45 Utility Shutoff Setup].
@freezed
abstract class UtilityShutoff with _$UtilityShutoff {
  const factory UtilityShutoff({
    required String id,
    required String propertyId,
    required String userId,

    /// One of: 'water', 'gas', 'electrical'
    required String utilityType,
    required String locationDescription,
    required bool isComplete,

    // ── Water-specific ───────────────────────────────────────────────────────
    String? valveType,
    String? turnDirection,

    // ── Gas-specific ─────────────────────────────────────────────────────────
    /// [#45] Gas company emergency phone number.
    String? gasCompanyPhone,

    // ── Electrical-specific ──────────────────────────────────────────────────
    /// [#45] Text description of main breaker panel location.
    String? mainBreakerLocation,
    /// [#45] Amperage rating of main breaker (e.g. 200).
    int? mainBreakerAmperage,
    /// Circuit directory: list of {number, label, amps, area} maps.
    /// Use [UtilityShutoffBreakers.breakers] for the typed view.
    @Default([]) List<Map<String, dynamic>> circuitDirectory,

    // ── General ──────────────────────────────────────────────────────────────
    @Default([]) List<String> toolsRequired,
    String? specialInstructions,

    /// HOW steps, in order (jsonb array of strings).
    @Default([]) List<String> steps,

    /// Utility company name (outages and emergencies line).
    String? companyName,

    /// Utility company phone.
    String? companyPhone,

    /// When the user last confirmed the shutoff works ("LAST TESTED").
    DateTime? lastVerifiedAt,

    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UtilityShutoff;

  factory UtilityShutoff.fromJson(Map<String, dynamic> json) =>
      _$UtilityShutoffFromJson(json);
}

/// Display helpers for [UtilityShutoff.utilityType].
extension UtilityTypeLabel on String {
  String get utilityLabel => switch (this) {
        'water' => 'Water Shutoff',
        'gas' => 'Gas Shutoff',
        'electrical' => 'Electrical Panel',
        _ => this,
      };
}

/// Typed access to [UtilityShutoff.circuitDirectory].
extension UtilityShutoffBreakers on UtilityShutoff {
  List<BreakerEntry> get breakers =>
      circuitDirectory.map(BreakerEntry.fromJson).toList();
}
