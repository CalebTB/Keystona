/// SharedPreferences keys for motion.
abstract final class MotionPrefs {
  /// Set once the first-launch arch (A1) has played on this install. P2 reads
  /// it; Developer, "Replay first launch" clears it.
  static const String firstLaunchArchSeenKey = 'first_launch_arch_seen';
}
