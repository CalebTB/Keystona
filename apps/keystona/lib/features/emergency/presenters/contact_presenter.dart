import '../contacts_copy.dart';
import '../models/emergency_contact.dart';

/// Pure display rules for an [EmergencyContact].
///
/// Naming (decision D10): the title is `company_name` when there is one, else
/// `name`. The person to ask for is stored in `name` only when a company is
/// present, so rows saved by the old form (name only, or name plus company)
/// keep displaying correctly.
abstract final class ContactPresenter {
  /// The business or person this row is called by.
  static String title(EmergencyContact c) {
    final company = c.companyName?.trim();
    return (company != null && company.isNotEmpty) ? company : c.name;
  }

  /// The person to ask for; null unless a company is the title.
  static String? person(EmergencyContact c) {
    final company = c.companyName?.trim();
    if (company == null || company.isEmpty) return null;
    final name = c.name.trim();
    return (name.isEmpty || name == company) ? null : name;
  }

  /// Up to two letters: "J&R Plumbing" is JR, "Summit Heating & Air" is SH.
  static String initials(String title) {
    final words = title.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    final first = words.first;
    final letters = RegExp(r'[A-Za-z0-9]');
    final firstLetters = letters.allMatches(first).map((m) => m.group(0)!);
    if (first.contains('&') && firstLetters.length >= 2) {
      return firstLetters.take(2).join().toUpperCase();
    }
    final picks = words
        .map((w) => letters.firstMatch(w)?.group(0))
        .whereType<String>()
        .take(2);
    final result = picks.join().toUpperCase();
    return result.isEmpty ? '?' : result;
  }

  /// Short uppercase category used in meta lines and filters.
  static String categoryShort(String category) => switch (category) {
        'hvac_tech' => 'HVAC',
        'general_contractor' => 'CONTRACTOR',
        'insurance_agent' => 'INSURANCE',
        _ => category.categoryLabel.toUpperCase(),
      };

  /// `PLUMBER · MON–FRI 7–5`, or the person to ask for when there are no
  /// hours, or the category alone.
  static String meta(EmergencyContact c) {
    final category = categoryShort(c.category);
    final hours = c.availableHours?.trim();
    if (hours != null && hours.isNotEmpty) {
      return '$category · ${hours.toUpperCase()}';
    }
    final who = person(c);
    if (who != null) return '$category · ${ContactsCopy.askFor(who)}';
    return category;
  }

  /// `(256) 555-0186` for ten digits; anything else is shown as typed.
  static String formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10 && !phone.trim().startsWith('+')) {
      return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-'
          '${digits.substring(6)}';
    }
    return phone.trim();
  }

  /// What the search box matches against.
  static String searchText(EmergencyContact c) =>
      '${title(c)} ${c.name} ${meta(c)}'.toLowerCase();
}
