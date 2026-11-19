import '../../subscription/models/free_limits.dart';

/// Free-plan limits for contacts (decision D11), enforced on the client.
abstract final class ContactLimits {
  /// Contacts a free user can keep.
  static const int freeContacts = FreeLimits.contacts;

  /// Contacts a free user can pin to the Emergency page.
  static const int freePins = FreeLimits.pins;

  static bool canAdd({required int count, required bool premium}) =>
      premium || count < freeContacts;

  static bool canPin({required int pinned, required bool premium}) =>
      premium || pinned < freePins;
}
