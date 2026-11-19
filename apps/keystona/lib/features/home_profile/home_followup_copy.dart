import '../../core/widgets/upgrade_sheet.dart';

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
  static const UpgradeSheetConfig upgradeSheet = UpgradeSheetConfig(
    eyebrow: 'FREE PLAN · SET-ASIDE PLAN',
    headline: 'Plan what to set aside',
    body:
        'The year-by-year set-aside plan, and a monthly amount that covers '
        'every replacement, are part of Premium.',
    ctaLabel: 'See the plan with Premium',
    triggerKey: 'home_set_aside',
  );
}
