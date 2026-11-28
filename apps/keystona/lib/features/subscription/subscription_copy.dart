/// Copy shared by Plan, Premium and the upgrade sheet (kit:
/// design/source/SettingsPlan, SettingsPremium, TierLimit). Prices and dates
/// are never typed here: they come from the store offering.
abstract final class SubscriptionCopy {
  // Plan
  static const String planTitle = 'Your plan';
  static const String planFree = 'FREE';
  static const String planPremium = 'PREMIUM';
  static const String planUsing = "What you're using";
  static const String planTryPremium = 'Try Premium free for 30 days';

  /// `You're at the project limit — Premium lifts every cap.` ([noun] is
  /// singular: project, document, contact).
  static String planAtLimit(String noun) =>
      "You're at the $noun limit — Premium lifts every cap.";
  static const String nounProject = 'project';
  static const String nounDocument = 'document';
  static const String nounContact = 'contact';
  static const String planSeePremium = 'See Premium';
  static const String planLoadError = "Couldn't load your plan.";
  static const String planBack = 'Settings';
  static const String planEyebrow = 'SETTINGS';

  /// `SINCE JUN 2026`
  static String planSince(String monthYear) => 'SINCE $monthYear';
  static const String planPerYear = 'a year';
  static const String planPerMonth = 'a month';
  static const String planPaidAppStore = 'Apple · App Store';
  static const String planPaidPlayStore = 'Google · Google Play';
  static const String planPaidOther = 'Your app store';
  static const String planManagePlay = 'Manage in Google Play';
  static const String planManageOther = 'Manage subscription';
  static const String planSwitchYearly = 'Switch to yearly';
  static const String planCancelPlan = 'Cancel plan';
  static const String planRenewsLabel = 'RENEWS';
  static const String planEndsLabel = 'ENDS';
  static const String planEveryMonth = 'Every month';

  /// `Every Nov 4`
  static String planEvery(String monthDay) => 'Every $monthDay';

  /// `Nov 1, before you’re charged`
  static String planReminderValue(String date) =>
      '$date, before you’re charged';

  /// `RENEWS NOV 4, 2027` / `ENDS NOV 4, 2027`
  static String planRenewsOn(String date, {required bool renews}) =>
      '${renews ? planRenewsLabel : planEndsLabel} ${date.toUpperCase()}';

  /// `CANCEL BEFORE NOV 4 AND YOU WON’T BE CHARGED · YOUR RECORDS STAY EITHER WAY`
  static String planTrialFooter(String date) =>
      'CANCEL BEFORE ${date.toUpperCase()} AND YOU WON’T BE CHARGED · '
      'YOUR RECORDS STAY EITHER WAY';
  static const String planCancelledFooter =
      'YOU WON’T BE CHARGED · YOUR RECORDS STAY EITHER WAY';
  static const String planPremiumFooter =
      'IF YOU CANCEL, EVERYTHING YOU ADDED STAYS';

  /// Premium granted by the account itself (no store subscription to show).
  static const String planAccountStatus = 'ACTIVE ON YOUR ACCOUNT';
  static const String planAccountFooter =
      'EVERY LIMIT IS LIFTED · YOUR RECORDS STAY EITHER WAY';
  static const String planSwitchTitle = 'Switch plans?';
  static String planSwitchBody(String target) =>
      'Your plan changes to $target. The store handles the billing.';
  static const String planSwitchConfirm = 'Switch';
  static const String planSwitchKeep = 'Keep my plan';
  static const String planActionFailed =
      "Couldn't open the store. Try again in a moment.";
  static const String planManageApple = 'Manage in the App Store';
  static const String planSwitchMonthly = 'Switch to monthly';
  static const String planCancelTrial = 'Cancel trial';
  static const String planFirstCharge = 'FIRST CHARGE';
  static const String planThenRenews = 'THEN RENEWS';
  static const String planPaidWith = 'PAID WITH';
  static const String planReminder = 'REMINDER';
  static const String usageDocuments = 'Documents';
  static const String usageProjects = 'Projects';
  static const String usageContacts = 'Contacts';
  static const String usageScans = 'Smart scans';

  /// `FREE TRIAL · 26 DAYS LEFT`
  static String trialDaysLeft(int days) =>
      'FREE TRIAL · $days ${days == 1 ? 'DAY' : 'DAYS'} LEFT';

  // Premium (paywall)
  static const String premiumHeadline = 'Keep the whole record.';
  static const String premiumSub =
      "Everything you've added stays free. Premium removes the limits and does the busywork for you.";
  static const String premiumPill = '★ PREMIUM';
  static const String restore = 'Restore';
  static const String closeSemantics = 'Close';
  static const String premiumLoadError = "Couldn't load Premium plans.";
  static const String premiumFeaturesSemantics = 'What Premium includes';
  static const String planPickerSemantics = 'Plan';
  static const String timelineSemantics = 'How the trial works';
  static const String ctaSubscribe = 'Subscribe';
  static const String terms = 'Terms';
  static const String privacy = 'Privacy';
  static const String notConfiguredTitle = "Premium isn't available yet";
  static const String notConfiguredBody =
      "Purchases aren't set up in this build. Everything you've added stays free.";
  static const String notConfiguredClose = 'Back to settings';
  static const String alreadyPremiumTitle = 'You have Premium';
  static const String alreadyPremiumBody =
      'Every limit is lifted. Your plan and billing details are on your plan page.';
  static const String alreadyPremiumCta = 'See your plan';
  static const String premiumTitle = 'Premium';
  static const String premiumOn = 'PREMIUM IS ON';
  static const String premiumOnTitle = 'Thanks — you’re all set.';
  static const String premiumRenews = 'Renews';
  static const String premiumEnds = 'Ends';
  static const String premiumManage = 'Manage';
  static const String welcome = 'Welcome to Premium';
  static const String restored = 'Premium restored';
  static const String nothingToRestore = 'No purchases to restore';
  static const String nothingToRestoreSub =
      'Try the Apple ID or Google account you bought with.';
  static const String purchaseFailed = "Couldn't complete the purchase";
  static const String storeUnavailable = 'The store is not available right now';
  static const String storeUnavailableSub = 'Try again in a moment.';
  static const String ctaStartTrial = 'Start my free month';
  static const String planYearly = 'Yearly';
  static const String planMonthly = 'Monthly';
  static const String monthlyNote = 'CANCEL ANY TIME';
  static const String timelineToday = 'TODAY';
  static const String timelineTodayBody = 'Everything unlocks';
  static const String timelineDay27 = 'DAY 27';
  static const String timelineDay27Body = 'We remind you';
  static const String timelineDay30 = 'DAY 30';

  /// `SAVE 33%`
  static String savePill(int percent) => 'SAVE $percent%';

  /// DAY 30 text: `$79.99 for the year`.
  static String chargeYearly(String price) => '$price for the year';

  /// DAY 30 text: `$9.99, then monthly`.
  static String chargeMonthly(String price) => '$price, then monthly';

  /// Fine print with the free trial.
  static String finePrintTrial({
    required String price,
    required bool yearly,
    required String store,
  }) =>
      'Free for 30 days, then $price ${yearly ? planPerYear : planPerMonth}. '
      'Cancel in the $store any time before your trial ends and you won’t be '
      'charged.';

  /// Fine print when the account has used its free trial.
  static String finePrintNoTrial({
    required String price,
    required bool yearly,
    required String store,
  }) =>
      '$price ${yearly ? planPerYear : planPerMonth}. '
      'Cancel in the $store any time.';

  /// `$6.67 A MONTH · BILLED ONCE`
  static String perMonthBilledOnce(String perMonth) =>
      '$perMonth A MONTH · BILLED ONCE';

  // Upgrade sheet
  static const String notNow = 'Not now';
  static const String seePremium = 'See Premium';

  /// Mono line under the sheet's call to action, built from the offering.
  static String sheetFineTrial(String price, {required bool yearly}) =>
      '30 DAYS FREE · THEN ${price.toUpperCase()} '
      '${yearly ? 'A YEAR' : 'A MONTH'} · CANCEL ANY TIME';
  static String sheetFineNoTrial(String price, {required bool yearly}) =>
      '${price.toUpperCase()} ${yearly ? 'A YEAR' : 'A MONTH'} · CANCEL ANY TIME';
}
