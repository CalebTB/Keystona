/// Timing of the Emergency offline cache (not visual; kept here so feature
/// code holds no inline numbers).
abstract final class EmergencyCacheTimings {
  /// Longest a photo download may take before it is abandoned.
  static const Duration photoDownloadTimeout = Duration(seconds: 30);

  /// Syncs triggered by plain reads run at most this often.
  static const Duration minSyncGap = Duration(minutes: 1);
}
