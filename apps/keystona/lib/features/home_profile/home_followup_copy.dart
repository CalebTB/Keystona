/// Copy added with the Home-profile follow-ups (2026-10-21). The kit has no
/// text for these; review with the rest of the invented copy.
abstract final class HomeFollowupCopy {
  // History entry removal.
  static const String logRemove = 'Remove this entry';
  static const String logRemoved = 'Entry removed.';
  static const String logRemoveFailed =
      "Couldn't remove that entry. Try again.";

  // Locked "What to set aside" (free plan).
  static const String setAsideLocked =
      'See what to set aside each year, and a monthly amount that covers it, '
      'with Premium.';
  static const String setAsideUnlock = 'Unlock with Premium';
  static const String upgradeHeadline = 'Plan what to set aside';
  static const String upgradeReason =
      'The year-by-year set-aside plan is part of Premium.';
  static const List<String> upgradeFeatures = [
    'A year-by-year plan for what to set aside',
    'A monthly amount that covers every replacement',
    'Unlimited photos on every system and appliance',
  ];
  static const String upgradeKey = 'home_set_aside';
}
