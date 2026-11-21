/// Copy shared by the Settings screens (kit: design/source/Settings*.dc.html).
/// Lines marked "invented" are not drawn in the kit. Tracks add their own
/// strings to their own copy files and read the shared ones from here.
abstract final class SettingsCopy {
  static const String title = 'Settings';
  static const String backToSettings = 'Settings';
  static const String eyebrow = 'SETTINGS';
  static const String eyebrowData = 'SETTINGS · DATA';
  static const String brand = 'KEYSTONA';

  // Hub sections
  static const String sectionHome = 'HOME';
  static const String sectionApp = 'APP';
  static const String sectionSubscription = 'SUBSCRIPTION';
  static const String sectionData = 'DATA';
  static const String sectionSupport = 'SUPPORT';

  // Hub rows
  static const String rowReminders = 'Turned-off reminders';
  static const String rowNotifications = 'Notifications';
  static const String rowPlan = 'Plan';
  static const String rowRestore = 'Restore purchases';
  static const String rowExport = 'Export your record';
  static const String rowStorage = 'Storage';
  static const String rowHelp = 'Help & FAQ';
  static const String rowContact = 'Contact support';
  static const String rowTerms = 'Terms & privacy';
  static const String logOut = 'Log out';
  static const String deleteAccount = 'Delete account';
  static const String premiumPill = 'PREMIUM';

  /// `5 off` on the Turned-off reminders row.
  static String remindersOff(int count) => '$count off';

  /// `12 docs · 340 MB` on the Storage row.
  static String storage(int docs, String size) =>
      '$docs ${docs == 1 ? 'doc' : 'docs'} · $size';

  // Profile
  static const String profileTitle = 'Profile';
  static const String save = 'Save';
  static const String nameLabel = 'NAME';
  static const String emailLabel = 'EMAIL';
  static const String emailLocked =
      'TIED TO YOUR SIGN-IN · CONTACT SUPPORT TO CHANGE IT';
  static const String passwordLabel = 'PASSWORD';
  static const String passwordChange = 'Change';
  static const String passwordCancel = 'Cancel';
  static const String currentPassword = 'CURRENT PASSWORD';
  static const String newPassword = 'NEW PASSWORD';
  static const String passwordHelp = '8+ CHARACTERS · MIX IN A NUMBER OR SYMBOL';
  static const String signedInOn = 'SIGNED IN ON';
  static const String thisDevice = 'THIS DEVICE';

  // Help
  static const String helpTitle = 'Help';
  static const String helpSearch = 'Search help';
  static const String helpCommon = 'COMMON QUESTIONS';
  static const String helpResults = 'RESULTS';
  static const String helpNoMatch = 'Nothing matches — ask us below.';
  static const String helpStuck = 'Still stuck? Email us';
  static const String helpReply = 'A REAL PERSON REPLIES WITHIN A DAY';

  // Export
  static const String exportTitle = 'Export your home’s record';
  static const String exportMore = 'MORE EXPORTS';
  static const String exportYours = 'Your data is always yours';
  static const String exportRequest = 'Request a copy';

  // Delete dialog
  static const String deleteTitle = 'Delete your account?';
  static const String deleteKeep = 'Keep my account';
  static const String deleteConfirm = 'Delete my account';
  static const String deleteTypeLabel = 'TYPE DELETE TO CONFIRM';
  static const String deleteWord = 'DELETE';
  static const String deleteSaveCopy = 'Save a copy of your record first →';

  /// The confirmation matcher: case-insensitive, trimmed.
  static bool isDeleteWord(String typed) =>
      typed.trim().toUpperCase() == deleteWord;
}

/// Hub, Profile and Help copy added by Track A. "Invented" lines are not drawn
/// in the kit and are listed in the track report.
abstract final class SettingsHubCopy {
  static const String rowHome = 'Home';
  static const String rowNotifications = 'Notifications';
  static const String rowPlanFree = 'Free';
  static const String rowPlanTrial = 'Free trial'; // invented
  static const String rowPlanPremium = 'Premium'; // invented
  static const String rowContactValue = 'Replies in a day';
  static const String premiumCardPill = '30 DAYS FREE';
  static const String premiumCardPlan = 'FREE PLAN';
  static const String premiumCardTitle = 'Keep the whole record with Premium';
  static const String premiumCardBody =
      'Unlimited documents, Smart scan, and the Home History Report you can '
      'hand to a buyer.';
  static const String premiumCardDocuments = 'DOCUMENTS';
  static const String premiumCardCta = 'See Premium';
  static const String ownerEyebrow = 'OWNER';
  static const String madeFor = 'MADE FOR HOMEOWNERS';
  static const String restored = 'Purchases restored'; // invented
  static const String nothingToRestore = 'No purchases to restore'; // invented
  static const String restoreFailed =
      "Couldn't restore purchases. Try again."; // invented
  static const String loadFailed =
      "Couldn't load your usage and plan."; // invented
  static const String retry = 'Try again'; // invented
  static const String youFallback = 'You';

  /// `KEYSTONA 1.0 (42) · MADE FOR HOMEOWNERS`
  static String footer(String? version) => version == null
      ? '$brandUpper · $madeFor'
      : '$brandUpper $version · $madeFor';
  static const String brandUpper = 'KEYSTONA';

  /// `OWNER · 1428 ELM HOLLOW LN`
  static String owner(String? address) => address == null || address.isEmpty
      ? ownerEyebrow
      : '$ownerEyebrow · ${address.toUpperCase()}';

  /// `12 OF 25`
  static String usage(int used, int limit) => '$used OF $limit';

  // Profile
  static const String thisDevice = 'This device';
  static const String activeNow = 'ACTIVE NOW';
  static const String signOutOthers = 'Sign out of other devices';
  static const String signedOutOthers = 'Signed out of other devices'; // invented
  static const String nameMissing = 'Add your name.';
  static const String currentPasswordMissing = 'Enter your current password.';
  static const String newPasswordShort = 'Use at least 8 characters.';
  static const String saved = 'Profile saved'; // invented
  static const String saveFailed = "Couldn't save your profile."; // invented
  static const String nameRequired = 'Enter your name'; // invented
  static const String wrongPassword = 'Current password is wrong'; // invented
  static const String passwordChanged = 'Password changed'; // invented
  static const String passwordFailed =
      "Couldn't change your password."; // invented
  static const String strengthTooShort = 'TOO SHORT';
  static const String strengthWeak = 'WEAK';
  static const String strengthOkay = 'OKAY';
  static const String strengthGood = 'GOOD';
  static const String strengthStrong = 'STRONG';

  // Help
  static const String terms = 'Terms';
  static const String privacy = 'Privacy';
  static const String whatsNew = "What's new";
  static const String topicStart = 'Getting started';
  static const String topicDocs = 'Documents';
  static const String topicEmergency = 'Emergency';
  static const String topicPlan = 'Plans & billing';
  static const String noMailApp = 'No mail app found'; // invented

  /// `2 ARTICLES` / `1 ARTICLE`
  static String articles(int n) => '$n ${n == 1 ? 'ARTICLE' : 'ARTICLES'}';
}

/// Export and Delete copy added by Track C. "Invented" lines are not drawn in
/// the kit and are listed in the track report.
abstract final class SettingsDataCopy {
  // ── Export and Delete (Track C). "invented" lines are not in the kit. ──

  static const String exportBrand = 'Keystona';
  static const String reportTitle = 'Home History Report';
  static const String reportBody =
      'The CarFax for your house. Hand it to a buyer, an insurer or an '
      'appraiser.';
  static const String reportPreviewTitle = 'Home History\nReport';
  static const String statSystems = 'SYSTEMS + AGES';
  static const String statMaintenance = 'MAINTENANCE DONE';
  static const String statDocs = 'DOCS · WARRANTIES';
  static String statProjects(String money) => 'PROJECTS · $money';
  static const String unlockPremium = 'Unlock with Premium';

  /// Invented: the Premium button on the report card (the kit draws only free).
  static const String openReport = 'Build my report';

  static const String exportAllDocs = 'All documents';
  static String exportAllDocsMeta(int files, String size) =>
      'ZIP · $files ${files == 1 ? 'FILE' : 'FILES'} · ${size.toUpperCase()}';
  static const String exportTasks = 'Tasks you’ve done';
  static String exportTasksMeta(int rows) =>
      'SPREADSHEET (CSV) · $rows ${rows == 1 ? 'ROW' : 'ROWS'}';
  static const String exportYoursBody =
      "On any plan, you can ask for a full copy of everything you've added. "
      'We email it within 2 days.';
  static String exportRequested(String weekday) =>
      'Requested ✓ · check your email $weekday';
  static const String exportSent = 'Sent ✓ · check your email';

  /// Invented: ready, but email is not set up so none went out.
  static const String exportReadyNoEmail =
      'Your copy is ready. We can’t email it yet, so we’ll be in touch.';

  /// Invented snackbars.
  static const String exportRateLimited =
      'You can ask for one copy a day. Try again tomorrow.';
  static const String exportFailed = 'We couldn’t ask for your copy. Try again.';
  static const String exportLoadFailed = 'We couldn’t load your export options.';
  static const String exportDocsRequested =
      'Requested ✓ · your documents are on their way';
  static const String csvEmpty = 'No finished tasks to export yet.';
  static const String csvFailed = 'We couldn’t build your spreadsheet. Try again.';
  static const String csvFileName = 'keystona-tasks-done.csv';

  // Delete dialog
  static const String deleteLead = 'This removes your home’s whole record — ';
  static const String deleteTail =
      ' and every photo. Your household loses access too.';

  /// Invented: shown when the counts are not loaded.
  static const String deleteLeadFallback =
      'This removes your home’s whole record — all your documents, '
      'completed tasks and projects and every photo. Your household loses '
      'access too.';
  static const String deleteWindowBold = '30 days to change your mind.';
  static String deleteWindowRest(String date) =>
      ' Log back in before $date and everything comes back. '
      'After that it’s gone for good.';

  /// Invented: Apple and Google keep billing until the user cancels.
  static const String deleteSubscriber =
      'Deleting your account doesn’t cancel your subscription. Cancel it in '
      'the App Store or Google Play, or you’ll keep being billed.';
  static const String deleteFailed =
      'We couldn’t delete your account. Nothing was changed. Try again.';

  /// Invented: the snackbar after signing back in during the window.
  static const String deletionRestored = 'Welcome back — your account is restored.';
  static const String deletionRestoredSub = 'Your deletion was cancelled.';
}
