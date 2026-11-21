import '../../core/widgets/upgrade_sheet.dart';
import '../subscription/models/free_limits.dart';

/// Copy for the Emergency contacts screens. Kit text is exact; lines marked
/// "invented" are not drawn by the kit and need review.
abstract final class ContactsCopy {
  // ── Kit: list ──────────────────────────────────────────────────────────────
  static const backToEmergency = 'Emergency';
  static const add = '+ Add';
  static const eyebrow = 'EMERGENCY · WORKS OFFLINE';
  static const title = 'Who to call';
  static const searchHint = 'Search names or trades';
  static const pinnedHeader = 'PINNED · SHOWN ON THE EMERGENCY PAGE';
  static const restHeader = 'EVERYONE ELSE';
  static const noMatch = 'No one matches. ';
  static const noMatchAction = 'Add someone';
  static const meterCaption = 'PREMIUM HAS NO LIMIT';

  static String meterTitle(int count, int limit) =>
      '$count of $limit contacts on Free';

  // ── Kit: filters ───────────────────────────────────────────────────────────
  static const filterAll = 'All';
  static const filterPinned = 'Pinned';

  // ── Kit: detail ────────────────────────────────────────────────────────────
  static const backToContacts = 'Who to call';
  static const edit = 'Edit';
  static const call = 'Call';
  static const text = 'Text';
  static const pin = 'Pin';
  static const pinned = 'Pinned';
  static const pinnedTag = 'PINNED';
  static const notPinnedTag = 'NOT PINNED';
  static const numbers = 'NUMBERS';
  static const main = 'MAIN';
  static const afterHours = 'AFTER HOURS';
  static const email = 'EMAIL';
  static const hours = 'HOURS';
  static const notes = 'NOTES';
  static const remove = 'Remove contact';
  static const badge247 = '24/7';

  // ── Kit: form ──────────────────────────────────────────────────────────────
  static const addTitle = 'Add a contact';
  static const cancel = 'Cancel';
  static const save = 'Save';
  static const pickFromPhone = 'Pick from my phone’s contacts';
  static const nameLabel = 'NAME';
  static const nameHint = 'e.g. Ridgeline Electric';
  static const personLabel = 'PERSON TO ASK FOR';
  static const optional = 'Optional';
  static const whatTheyDo = 'WHAT THEY DO';
  static const phoneLabel = 'PHONE';
  static const phoneHint = '(256) 555-0100';
  static const nameMissing = 'Add a name.';
  static const phoneMissing = 'Add a phone number.';
  static const phoneGood = 'LOOKS GOOD';
  static const addAfterHours = 'Add an after-hours number';
  static const afterHoursLabel = 'AFTER-HOURS NUMBER';
  static const emailLabel = 'EMAIL';
  static const answers247 = 'Answers 24/7';
  static const answers247Helper = 'SHOWS A 24/7 TAG';
  static const pinToggle = 'Pin to the Emergency page';
  static const notesLabel = 'NOTES';
  static const notesHint = 'License number, callout fee, gate code…';
  static const notesHelper = 'NOTES ARE SAVED ON YOUR PHONE TOO';

  static String phoneNeeds(int sofar) => 'NEEDS 10 DIGITS · $sofar SO FAR';

  static String pinHelper(int used, int limit) =>
      'UP TO $limit PINNED · $used USED';

  static String footerCount(int count, int limit) =>
      '$count OF $limit CONTACTS ON FREE';

  // ── Invented (not drawn by the kit) ────────────────────────────────────────
  static const emptyTitle = 'No one to call yet';
  static const emptyBody =
      'Add a plumber, an electrician, a neighbor. Pin the ones you would call first.';
  static const emptyAction = 'Add a contact';
  static const loadError = 'Couldn’t load your contacts.';
  static const notFoundTitle = 'Contact not found';
  static const notFoundBody = 'This contact was removed.';
  static const needsConnection =
      'You’re offline. Connect to the internet to make changes.';
  static const saveFailed = 'Couldn’t save the contact. Try again.';
  static const removeFailed = 'Couldn’t remove the contact. Try again.';

  /// The contact is hired on a project (invented; the kit has no copy).
  static const removeInUse =
      'This contact is on a project. Remove them from the project first.';
  static const pinFailed = 'Couldn’t update the pin. Try again.';
  static const dialFailed = 'Couldn’t open the phone app.';
  static const permissionDenied =
      'Allow Contacts access in Settings to pick from your phone.';
  static const pickFailed = 'Couldn’t read that contact.';
  static const confirmTitle = 'Remove this contact?';
  static const confirmAction = 'Remove';
  static const editTitle = 'Edit contact';
  static const pinHelperPremium = 'SHOWN ON THE EMERGENCY PAGE';
  static const hoursLabel = 'HOURS';
  static const hoursHint = 'e.g. Mon–Fri 7–5';
  static String confirmBody(String name) =>
      'Remove $name from Who to call? This can’t be undone.';
  static String removed(String name) => '$name removed.';
  static String askFor(String person) => 'ASK FOR ${person.toUpperCase()}';
  static String callLabel(String name) => 'Call $name';

  // ── Upgrade sheets (invented) ──────────────────────────────────────────────
  static const limitKey = 'emergency_contacts_limit';
  static const pinLimitKey = 'emergency_contacts_pin_limit';

  static const UpgradeSheetConfig limitSheet = UpgradeSheetConfig(
    eyebrow:
        'FREE PLAN · ${FreeLimits.contacts} OF ${FreeLimits.contacts} '
        'CONTACTS',
    headline: 'Add more people to call',
    body:
        'Free has room for ${FreeLimits.contacts} contacts. Premium has no '
        'limit.',
    ctaLabel: 'Unlimited contacts with Premium',
    triggerKey: limitKey,
  );

  static const UpgradeSheetConfig pinSheet = UpgradeSheetConfig(
    eyebrow: 'FREE PLAN · ${FreeLimits.pins} OF ${FreeLimits.pins} PINNED',
    headline: 'Pin more contacts',
    body:
        'Free can pin ${FreeLimits.pins} contacts to the Emergency page. '
        'Premium pins as many as you want.',
    ctaLabel: 'Pin more with Premium',
    triggerKey: pinLimitKey,
  );
}
