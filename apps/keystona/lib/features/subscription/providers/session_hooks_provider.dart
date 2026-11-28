import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthChangeEvent;

import '../../auth/providers/auth_provider.dart';
import '../../settings/providers/pending_deletion_guard.dart';
import 'revenuecat_identity_provider.dart';
import 'subscription_provider.dart';

part 'session_hooks_provider.g.dart';

/// Reacts to every auth event for the whole app session (watched once by
/// `KeystonaApp`):
/// - signed in or restored session: RevenueCat `logIn(uid)`, then the
///   pending-deletion restore
/// - signed out: RevenueCat `logOut()` and a fresh `customerInfoStream`
///
/// Nothing here throws or blocks the router redirect.
@riverpod
void sessionHooks(Ref ref) {
  // Keep both alive while the app watches this provider.
  final identity = ref.watch(revenueCatIdentityProvider);
  final guard = ref.watch(pendingDeletionGuardProvider.notifier);

  Future<void> onEvent(AuthChangeEvent event, String? uid) async {
    if (uid == null || event == AuthChangeEvent.signedOut) {
      await identity.logOut();
      if (!ref.mounted) return;
      guard.onSignedOut();
      ref.invalidate(customerInfoStreamProvider);
      return;
    }
    if (event == AuthChangeEvent.tokenRefreshed ||
        event == AuthChangeEvent.userUpdated) {
      return;
    }
    await identity.syncUser(uid);
    if (!ref.mounted) return;
    ref.invalidate(customerInfoStreamProvider);
    await guard.onSignedIn(uid);
  }

  ref.listen(authStateProvider, (_, next) {
    final state = next.value;
    if (state == null) return;
    onEvent(state.event, state.session?.user.id);
  }, fireImmediately: true);
}
