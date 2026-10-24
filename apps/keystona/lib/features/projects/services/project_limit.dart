import '../../subscription/providers/subscription_provider.dart'
    show kFreeProjectLimit;

/// The free-plan project rule: 2 projects TOTAL, counting every project that
/// is not deleted whatever its status (planning, in progress, completed, on
/// hold). Deleting a project frees its slot. The repository enforces it;
/// the UI uses this to show the upsell and the "Free plan includes" note.
abstract final class ProjectLimit {
  static const int free = kFreeProjectLimit;

  static bool isReached({required int count, required bool isPremium}) =>
      !isPremium && count >= free;

  /// Slots left on the free plan; null for Premium (unlimited).
  static int? remaining({required int count, required bool isPremium}) =>
      isPremium ? null : (free - count).clamp(0, free);

  /// Footer copy on the empty screen (the kit prints it upper case).
  static String get planNote => 'Free plan includes $free projects';
}
