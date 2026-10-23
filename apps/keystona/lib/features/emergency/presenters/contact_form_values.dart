import '../models/emergency_contact.dart';
import 'contact_presenter.dart';

/// The fields of the Add / Edit contact form, and how they map to
/// `emergency_contacts` columns. Pure Dart so it is unit-testable.
class ContactFormValues {
  const ContactFormValues({
    this.name = '',
    this.person = '',
    this.phone = '',
    this.afterHours = '',
    this.email = '',
    this.hours = '',
    this.notes = '',
    this.category = 'plumber',
    this.is24x7 = false,
    this.pin = false,
  });

  /// Prefills from an existing row (edit). The NAME field shows the title and
  /// PERSON the person to ask for, so old rows read the same as before.
  factory ContactFormValues.from(EmergencyContact c) => ContactFormValues(
        name: ContactPresenter.title(c),
        person: ContactPresenter.person(c) ?? '',
        phone: c.phonePrimary,
        afterHours: c.phoneSecondary ?? '',
        email: c.email ?? '',
        hours: c.availableHours ?? '',
        notes: c.notes ?? '',
        category: c.category,
        is24x7: c.is24x7,
        pin: c.isFavorite,
      );

  final String name;
  final String person;
  final String phone;
  final String afterHours;
  final String email;
  final String hours;
  final String notes;
  final String category;
  final bool is24x7;
  final bool pin;

  /// Digits in [phone].
  int get phoneDigits => phone.replaceAll(RegExp(r'[^0-9]'), '').length;

  /// Ten digits, eleven starting with 1, or an international `+` number.
  bool get phoneValid {
    final trimmed = phone.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (trimmed.startsWith('+')) return digits.length >= 8;
    if (digits.length == 10) return true;
    return digits.length == 11 && digits.startsWith('1');
  }

  bool get canSave => name.trim().isNotEmpty && phoneValid;

  /// Column map for add / update. With a person, the NAME is the company and
  /// the person goes in `name`; without one, NAME is `name` and the company
  /// is cleared.
  Map<String, dynamic> toData() {
    final title = name.trim();
    final who = person.trim();
    String? orNull(String v) => v.trim().isEmpty ? null : v.trim();
    return {
      'name': who.isEmpty ? title : who,
      'company_name': who.isEmpty ? null : title,
      'category': category,
      'phone_primary': phone.trim(),
      'phone_secondary': orNull(afterHours),
      'email': orNull(email),
      'available_hours': orNull(hours),
      'is_24x7': is24x7,
      'is_favorite': pin,
      'notes': orNull(notes),
    };
  }

  ContactFormValues copyWith({
    String? name,
    String? person,
    String? phone,
    String? afterHours,
    String? email,
    String? hours,
    String? notes,
    String? category,
    bool? is24x7,
    bool? pin,
  }) => ContactFormValues(
        name: name ?? this.name,
        person: person ?? this.person,
        phone: phone ?? this.phone,
        afterHours: afterHours ?? this.afterHours,
        email: email ?? this.email,
        hours: hours ?? this.hours,
        notes: notes ?? this.notes,
        category: category ?? this.category,
        is24x7: is24x7 ?? this.is24x7,
        pin: pin ?? this.pin,
      );
}

/// The category chips the kit draws and the enum value each one stores.
/// "Utility" has no `contact_category` value yet (backend gap).
abstract final class ContactCategoryChips {
  static const List<({String value, String label})> all = [
    (value: 'plumber', label: 'Plumber'),
    (value: 'electrician', label: 'Electrician'),
    (value: 'hvac_tech', label: 'HVAC'),
    (value: 'insurance_agent', label: 'Insurance'),
    (value: 'general_contractor', label: 'Contractor'),
    (value: 'other', label: 'Other'),
  ];

  /// True when [category] is drawn as [chip]. Categories the kit has no chip
  /// for (roofer, neighbor, ...) light up Other and are kept until the user
  /// picks a different chip.
  static bool isSelected(String chip, String category) {
    if (chip != 'other') return chip == category;
    return !all.any((c) => c.value != 'other' && c.value == category);
  }
}
