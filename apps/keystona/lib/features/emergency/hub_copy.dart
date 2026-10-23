/// Copy for the Emergency Hub and its empty state. Kit copy is exact; lines
/// the kit does not draw are marked "invented" and listed in the sprint report.
abstract final class HubCopy {
  static const backLabel = 'Home';
  static const title = 'Emergency';

  // ── Header ────────────────────────────────────────────────────────────────
  static const offlinePrefix = 'WORKS OFFLINE';
  static const notSyncedYet = 'NOT SYNCED YET'; // invented
  static const emptyEyebrow = 'NOTHING SET UP YET';

  static String eyebrow(String? syncedAgo) => syncedAgo == null
      ? '$offlinePrefix · $notSyncedYet'
      : '$offlinePrefix · SYNCED $syncedAgo';

  static String readySubtitle(String? address, int ready, int total) {
    final count = '$ready of $total ready';
    return address == null || address.isEmpty ? count : '$address · $count';
  }

  // ── Call 911 ──────────────────────────────────────────────────────────────
  static const call911Title = 'Call 911';
  static const call911Body =
      'Fire, a gas smell, or anyone hurt — call first, then use this page';
  static const call911Failed =
      "Couldn't open the phone. Dial 911 yourself."; // invented

  // ── Sections ──────────────────────────────────────────────────────────────
  static String shutoffsLabel(int ready, int total) =>
      'SHUTOFFS · $ready OF $total READY';
  static String whoToCallLabel(int pinned) => 'WHO TO CALL · $pinned PINNED';
  static String allContacts(int total) => 'All $total';
  static const insuranceLabel = 'INSURANCE';

  // ── Shutoff rows ──────────────────────────────────────────────────────────
  static const ready = 'READY';
  static const notSetUp = 'NOT SET UP';
  static const setItUp = 'Set it up · 2 min';

  static String shutoffName(String type) => switch (type) {
        'water' => 'Water',
        'gas' => 'Gas',
        _ => 'Electrical panel',
      };

  /// What a row says before the shutoff has a location. Gas is the kit's;
  /// water and electrical are invented in the same voice.
  static String locationHint(String type) => switch (type) {
        'water' => 'Usually where the main pipe enters the house',
        'gas' => 'Usually at the meter outside',
        _ => 'Usually in the garage or basement',
      };

  static const pinnedContactsEmpty = 'Pin someone to call'; // invented
  static const insuranceEmpty = 'Add your policy'; // invented
  static const claimsSuffix = 'CLAIMS LINE';
  static const always = '24/7';
  static String callLabel(String name) => 'Call $name';
  static const callClaims = 'Call the claims line';

  // ── Empty screen ──────────────────────────────────────────────────────────
  static const emptyHeading = 'Be ready before you need it';
  static const emptyBody =
      'Ten minutes now saves panic later. Everything here works without '
      'internet — right when you need it most.';

  static String progressLabel(int ready, int total) =>
      '$ready OF $total READY';

  static const checklistWater = 'Water shutoff';
  static const checklistWaterCaption =
      'WHERE IT IS · WHICH WAY TO TURN · 2 MIN';
  static const checklistGas = 'Gas shutoff';
  static const checklistGasCaption = 'USUALLY AT THE METER · 2 MIN';
  static const checklistElectric = 'Electrical panel';
  static const checklistElectricCaption =
      'WHERE IT IS · WHICH BREAKER IS MAIN · 2 MIN';
  static const checklistContacts = 'Who to call';
  static const checklistContactsCaption =
      'A PLUMBER, AN ELECTRICIAN, A NEIGHBOR · 3 MIN';
  static const checklistInsurance = 'Insurance';
  static const checklistInsuranceCaption = 'POLICY NUMBER · CLAIMS LINE · 1 MIN';

  /// CTA names the next unfinished item. Water is the kit's; the rest are
  /// invented in the same voice.
  static String cta(HubNextStep next) => switch (next) {
        HubNextStep.water => 'Set up the water shutoff',
        HubNextStep.gas => 'Set up the gas shutoff',
        HubNextStep.electrical => 'Set up the electrical panel',
        HubNextStep.contacts => 'Add who to call',
        HubNextStep.insurance => 'Add your insurance',
      };

  // ── States ────────────────────────────────────────────────────────────────
  static const errorMessage = "Couldn't load Emergency. Call 911 still works.";
  static const noPropertyMessage =
      'Add your home first, then set up Emergency.'; // invented
  static const retry = 'Try again';

  // ── Offline ───────────────────────────────────────────────────────────────
  static const needsConnection =
      'Editing needs a connection. Emergency pages still open offline.';
}

/// The next unfinished item of the five-item readiness list.
enum HubNextStep {
  water,
  gas,
  electrical,
  contacts,
  insurance;

  /// The utility type behind a shutoff step, null for contacts / insurance.
  String? get utilityType => switch (this) {
        HubNextStep.water => 'water',
        HubNextStep.gas => 'gas',
        HubNextStep.electrical => 'electrical',
        _ => null,
      };
}
