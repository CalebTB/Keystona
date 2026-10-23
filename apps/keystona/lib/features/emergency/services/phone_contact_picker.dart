import 'package:flutter_contacts/flutter_contacts.dart';

/// Outcome of picking a contact from the phone's address book.
sealed class PhonePickResult {
  const PhonePickResult();
}

/// A contact was picked.
class PhonePicked extends PhonePickResult {
  const PhonePicked({
    required this.displayName,
    this.company,
    this.phone,
    this.email,
  });

  final String displayName;
  final String? company;
  final String? phone;
  final String? email;
}

/// The user closed the picker without choosing.
class PhonePickCancelled extends PhonePickResult {
  const PhonePickCancelled();
}

/// Contacts permission was refused.
class PhonePickDenied extends PhonePickResult {
  const PhonePickDenied();
}

/// Reads one contact from the phone. Behind an interface so tests use a fake.
abstract interface class PhoneContactPicker {
  Future<PhonePickResult> pick();
}

/// `flutter_contacts` implementation.
class FlutterPhoneContactPicker implements PhoneContactPicker {
  const FlutterPhoneContactPicker();

  @override
  Future<PhonePickResult> pick() async {
    final granted = await FlutterContacts.requestPermission(readonly: true);
    if (!granted) return const PhonePickDenied();
    final contact = await FlutterContacts.openExternalPick();
    if (contact == null) return const PhonePickCancelled();
    return PhonePicked(
      displayName: contact.displayName,
      company: contact.organizations.isEmpty
          ? null
          : contact.organizations.first.company,
      phone: contact.phones.isEmpty ? null : contact.phones.first.number,
      email: contact.emails.isEmpty ? null : contact.emails.first.address,
    );
  }
}
