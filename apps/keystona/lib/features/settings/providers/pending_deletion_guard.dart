import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'account_repository_provider.dart';

part 'pending_deletion_guard.g.dart';

/// What the guard tells the UI.
enum PendingDeletionNotice {
  /// Nothing to show.
  none,

  /// The user signed in during the 30-day window and the account is active
  /// again. The UI shows one snackbar, then calls `acknowledge()`.
  restored,
}

/// Restores an account that was scheduled for deletion when its owner signs
/// back in (kit: "Log back in before Nov 4 and everything comes back").
///
/// Started by `sessionHooksProvider`, which the app root watches, so this
/// lives for the app session without `keepAlive`. Track C owns the snackbar:
/// `ref.listen(pendingDeletionGuardProvider, ...)` and call `acknowledge()`.
@riverpod
class PendingDeletionGuard extends _$PendingDeletionGuard {
  String? _checkedUser;

  @override
  PendingDeletionNotice build() => PendingDeletionNotice.none;

  /// Call after a sign-in or restored session. One check per user per
  /// session; a failed check is retried on the next sign-in event.
  Future<void> onSignedIn(String uid) async {
    if (_checkedUser == uid) return;
    _checkedUser = uid;
    // Capture before the async gap: this provider may be disposed by then.
    final repository = ref.read(accountRepositoryProvider);
    try {
      final restored = await repository.cancelDeletion();
      if (restored && ref.mounted) state = PendingDeletionNotice.restored;
    } catch (_) {
      _checkedUser = null;
    }
  }

  /// Forget the user (sign-out) so the next sign-in checks again.
  void onSignedOut() {
    _checkedUser = null;
    state = PendingDeletionNotice.none;
  }

  /// The UI showed the snackbar.
  void acknowledge() => state = PendingDeletionNotice.none;
}
