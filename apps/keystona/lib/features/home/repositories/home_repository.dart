import '../models/home_snapshot.dart';

/// Data access for the Home tab. Screens and providers depend on this
/// interface only; tests override it with `FakeHomeRepository`.
///
/// Every method throws on failure (the UI catches and shows a snackbar). The
/// repository never sets [HomeSnapshot.online] or [HomeSnapshot.lastSynced];
/// the provider adds them.
abstract interface class HomeRepository {
  /// Loads everything the Home tab shows, in one pass. A user with no
  /// property gets a snapshot with a null `propertyId`.
  Future<HomeSnapshot> loadSnapshot();

  /// Writes `profiles.last_app_open = now`. Call once per session after the
  /// first render, never from `build()`.
  Future<void> markAppOpened();

  /// Writes `profiles.setup_guide_hidden_at = now`.
  Future<void> hideSetupGuide();

  /// Writes `profiles.reminders_reviewed_at = now`.
  Future<void> markRemindersReviewed();
}
