/// Copy of the setup states (kit: HomeEmptyPlain, HomeMidSetup, HomeSparse).
/// Lines marked "invented" are not drawn in the kit.
abstract final class SetupCopy {
  // Day one.
  static const String getSetUp = 'GET SET UP';
  static const String dayOneTitle = 'Three steps to your first score';
  static const String dayOneSub =
      'About 6 minutes. Your reminders and what to do next fill in as you go.';
  static const String allDoneTitle = 'Your home is set up.';
  static const String allDoneSub =
      'Your score, reminders and history are live. Keystona keeps them up to '
      'date from here.';
  static const String seeMyHome = 'See my home';
  static const String emptyCaption = 'Add your systems to get your score';

  // Mid setup.
  static const String setUpYourHome = 'SET UP YOUR HOME';
  static const String guideHelper =
      'Each step fills a ring above. Your score shows up after 30 days.';
  static const String hideGuide = 'Hide the setup guide';

  // Sparse.
  static const String finishSettingUp = 'FINISH SETTING UP';
  static const String hide = 'Hide';
  static const String nextPrefix = 'NEXT · ';

  /// Invented: the snackbar when hiding the guide fails to save.
  static const String hideFailed = 'Couldn’t hide the setup guide';

  /// "0 OF 3 DONE".
  static String doneCount(int done, int total) => '$done OF $total DONE';
}
