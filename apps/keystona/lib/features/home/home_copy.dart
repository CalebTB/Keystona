/// Copy of the Home tab that is not data (kit: design/source/Home*.dc.html).
/// Lines marked "invented" are not drawn in the kit.
abstract final class HomeCopy {
  static const String quickScan = 'Scan';
  static const String quickEmergency = 'Emergency';
  static const String quickAddTask = 'Add task';

  /// Toasts when a disabled quick action is tapped offline (HomeOffline).
  static const String offlineScan = 'Connect to the internet to scan';
  static const String offlineAddTask = 'Connect to the internet to add a task';

  static const String bell = 'Notifications';

  static const String tabComingUp = 'Coming up';
  static const String tabInsights = 'Insights';
  static const String tabDone = 'Done';
  static const String today = 'TODAY';

  /// Under the Coming up rows when the home is still being set up.
  static const String comingUpNote =
      'That’s all for now. Scan your roof, AC and appliances and their upkeep '
      'shows up here too.';
  static const String doneEmpty =
      'Nothing done yet. Your first check-off shows up here.';

  /// Invented: Coming up and Insights with nothing in them.
  static const String comingUpEmpty = 'Nothing coming up in the next 30 days.';
  static const String insightsEmpty = 'No insights right now.';

  static const String addMore = '+ ADD MORE';
  static const String yourHome = 'Your home';
  static const String heroEyebrow = 'HOME HEALTH';

  static const String doThisNext = 'DO THIS NEXT';
  static const String markDone = 'Mark done';
  static const String notNow = 'Not now';
  static const String snooze = 'Snooze';
  static const String doneWillSync = 'Done · will sync';
  static const String offlineNote =
      'YOU CAN STILL CHECK THINGS OFF · THEY SYNC LATER';
  static const String queuedNote =
      'SAVED ON THIS PHONE · SYNCS WHEN YOU’RE BACK ONLINE';

  /// Invented: Undo snackbar after Mark done.
  static const String markedDone = 'Marked done';

  /// Invented: the error view.
  static const String errorTitle = 'We couldn’t load your home';
  static const String errorBody = 'Check your connection and try again.';
  static const String errorEmergency = 'Emergency info still works offline';

  static String seeAll(int n) => 'See all $n ${n == 1 ? 'task' : 'tasks'}';
  static String tab(String label, int n) => '$label · $n';
  static const String hideBanner = 'Hide for now';
}
