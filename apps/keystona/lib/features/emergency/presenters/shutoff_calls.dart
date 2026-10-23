import '../models/emergency_contact.dart';
import '../models/utility_shutoff.dart';
import '../hub_copy.dart';
import '../shutoff_copy.dart';

/// One call card on a shutoff screen.
class ShutoffCallEntry {
  const ShutoffCallEntry({
    required this.title,
    required this.meta,
    required this.phone,
  });

  final String title;
  final String meta;
  final String phone;
}

/// Who to call from a shutoff screen: the pinned contact for the category
/// (plumber for water, electrician for electrical) and the utility company.
/// A card with no phone number is left out.
abstract final class ShutoffCalls {
  static List<ShutoffCallEntry> build(
    UtilityShutoff shutoff,
    List<EmergencyContact> contacts,
  ) {
    final type = shutoff.utilityType;
    return [
      if (type != 'gas') ?_pinned(type, contacts),
      ?_company(shutoff),
    ];
  }

  static ShutoffCallEntry? _pinned(
    String type,
    List<EmergencyContact> contacts,
  ) {
    final category = type == 'water' ? 'plumber' : 'electrician';
    final pinned = contacts
        .where(
          (c) =>
              c.isFavorite &&
              c.category == category &&
              c.phonePrimary.trim().isNotEmpty,
        )
        .firstOrNull;
    if (pinned == null) return null;
    final label = type == 'water'
        ? ShutoffCopy.pinnedPlumber
        : ShutoffCopy.pinnedElectrician;
    final hours = pinned.is24x7 ? HubCopy.always : pinned.availableHours?.trim();
    return ShutoffCallEntry(
      title: HubCopy.callLabel(contactTitle(pinned)),
      meta: [label, if (hours != null && hours.isNotEmpty) hours]
          .join(' · ')
          .toUpperCase(),
      phone: pinned.phonePrimary,
    );
  }

  static ShutoffCallEntry? _company(UtilityShutoff s) {
    if (s.utilityType == 'water') return null;
    final phone = (s.companyPhone ?? s.gasCompanyPhone)?.trim();
    if (phone == null || phone.isEmpty) return null;
    final name = s.companyName?.trim();
    final hasName = name != null && name.isNotEmpty;
    final gas = s.utilityType == 'gas';
    return ShutoffCallEntry(
      title: hasName
          ? HubCopy.callLabel(name)
          : gas
              ? ShutoffCopy.gasCompanyTitle
              : ShutoffCopy.powerCompanyTitle,
      meta: '${gas ? ShutoffCopy.gasCompanyMeta : ShutoffCopy.powerCompanyMeta}'
          ' · $phone',
      phone: phone,
    );
  }

  /// The contact's title: company when there is one, else the name.
  static String contactTitle(EmergencyContact c) {
    final company = c.companyName?.trim();
    return company == null || company.isEmpty ? c.name : company;
  }
}
