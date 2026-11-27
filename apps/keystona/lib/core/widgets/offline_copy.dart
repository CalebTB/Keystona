/// Words of the one offline banner (`OfflineBanner`): the title, the sync
/// phases and, per screen, the second line that says what still works.
abstract final class OfflineCopy {
  static const String title = 'You’re offline';

  /// Second line on the Phases and Budget screens (kit HomeOffline).
  static const String emergencyWorks = 'EMERGENCY STILL WORKS';

  /// Home: the kit's line, with the time of the last sync when known.
  static String home(String? lastSynced) => lastSynced == null
      ? emergencyWorks
      : '$emergencyWorks · LAST SYNCED ${lastSynced.toUpperCase()}';

  /// Docs (board D5, "uploads will finish when you're back").
  static const String docs = 'UPLOADS WILL FINISH WHEN YOU’RE BACK';

  /// Tasks (board D9, "your changes will sync").
  static const String tasks = 'YOUR CHANGES WILL SYNC';

  /// Projects: every write is guarded with "You're offline..." copy.
  static const String projects = 'EDITS NEED A CONNECTION'; // invented

  /// Settings: saving and plan changes need the server.
  static const String settings = 'SAVING NEEDS A CONNECTION'; // invented

  /// Sync phases, after reconnecting (Tasks).
  static String syncing(int n) =>
      'Back online · syncing $n ${n == 1 ? 'change' : 'changes'}';
  static const String allSynced = 'All synced';
}
