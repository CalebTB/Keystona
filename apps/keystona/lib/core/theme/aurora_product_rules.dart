/// Product time rules: plan and trial timings that are not motion.
abstract final class AuroraProductRules {
  /// Free trial length.
  static const Duration trialLength = Duration(days: 30);

  /// The trial reminder is due this long before the first charge.
  static const Duration trialReminderLead = Duration(days: 3);

  /// A silenced upgrade gate stays quiet this long after its last dismissal.
  static const Duration upgradeThrottleWindow = Duration(days: 7);
}
