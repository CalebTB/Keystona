import '../hub_copy.dart';
import '../models/emergency_contact.dart';
import '../models/insurance_policy.dart';
import 'shutoff_calls.dart';

/// Text for the contact and insurance rows on the Hub.
abstract final class HubRows {
  /// Up to two initials: "J&R Plumbing" -> "JP", "Ridgeline" -> "R".
  static String initials(String title) {
    final words = title
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => String.fromCharCode(w.runes.first).toUpperCase())
        .toList();
    return words.take(2).join();
  }

  static String contactTitle(EmergencyContact c) =>
      ShutoffCalls.contactTitle(c);

  /// "PLUMBER · (256) 555-0186", or the hours when they are set and the
  /// contact is not 24/7.
  static String contactMeta(EmergencyContact c) {
    final hours = c.availableHours?.trim();
    final tail = !c.is24x7 && hours != null && hours.isNotEmpty
        ? hours
        : c.phonePrimary;
    return '${c.category.categoryLabel} · $tail'.toUpperCase();
  }

  /// "Homeowners · Statewide Mutual".
  static String insuranceTitle(InsurancePolicy p) =>
      '${p.policyType.policyTypeLabel} · ${p.carrier}';

  /// "POLICY HO-4471-882 · CLAIMS LINE".
  static String insuranceMeta(InsurancePolicy p) {
    final number = p.policyNumber?.trim();
    final claims = p.claimsPhone?.trim();
    return [
      if (number != null && number.isNotEmpty) 'Policy $number',
      if (claims != null && claims.isNotEmpty) HubCopy.claimsSuffix,
    ].join(' · ').toUpperCase();
  }
}
