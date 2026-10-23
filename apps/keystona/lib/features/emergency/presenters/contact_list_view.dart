import '../models/emergency_contact.dart';
import 'contact_presenter.dart';

/// The filter chips on the contacts list. A category the kit has no chip for
/// (roofer, neighbor, ...) shows under All only.
enum ContactFilter {
  all,
  pinned,
  plumber,
  electrician,
  hvac,
  insurance,
  contractor;

  String get label => switch (this) {
        all => 'All',
        pinned => 'Pinned',
        plumber => 'Plumber',
        electrician => 'Electrician',
        hvac => 'HVAC',
        insurance => 'Insurance',
        contractor => 'Contractors',
      };

  bool matches(EmergencyContact c) => switch (this) {
        all => true,
        pinned => c.isFavorite,
        plumber => c.category == 'plumber',
        electrician => c.category == 'electrician',
        hvac => c.category == 'hvac_tech',
        insurance => c.category == 'insurance_agent',
        contractor => c.category == 'general_contractor',
      };
}

/// Contacts after the filter and search, split into the two list sections.
class ContactListView {
  const ContactListView({required this.pinned, required this.rest});

  factory ContactListView.build(
    List<EmergencyContact> contacts, {
    required ContactFilter filter,
    required String query,
  }) {
    final q = query.trim().toLowerCase();
    final shown = contacts.where(
      (c) =>
          filter.matches(c) &&
          (q.isEmpty || ContactPresenter.searchText(c).contains(q)),
    );
    return ContactListView(
      pinned: shown.where((c) => c.isFavorite).toList(),
      rest: shown.where((c) => !c.isFavorite).toList(),
    );
  }

  final List<EmergencyContact> pinned;
  final List<EmergencyContact> rest;

  bool get isEmpty => pinned.isEmpty && rest.isEmpty;
}

/// The contact with [id], or null when it is not in [contacts].
EmergencyContact? findContact(List<EmergencyContact> contacts, String id) =>
    contacts.where((c) => c.id == id).firstOrNull;
