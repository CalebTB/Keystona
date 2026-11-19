import 'package:purchases_flutter/purchases_flutter.dart';

/// The three SDK calls identity needs, so tests use a fake.
abstract interface class PurchasesGateway {
  Future<void> logIn(String appUserId);
  Future<void> logOut();
  Future<bool> isAnonymous();
}

/// The real SDK. Only used when RevenueCat is configured.
class SdkPurchasesGateway implements PurchasesGateway {
  const SdkPurchasesGateway();

  @override
  Future<void> logIn(String appUserId) async {
    await Purchases.logIn(appUserId);
  }

  @override
  Future<void> logOut() async {
    await Purchases.logOut();
  }

  @override
  Future<bool> isAnonymous() => Purchases.isAnonymous;
}

/// Keeps the RevenueCat app user id equal to the Supabase uid, so a purchase
/// maps to a profile (webhook) and the next account on the device does not
/// inherit it.
///
/// Never throws: identity must not break sign-in. Every call is a no-op while
/// RevenueCat is not configured (no store keys yet).
class RevenueCatIdentity {
  RevenueCatIdentity(this._gateway, {required bool Function() configured})
    : _configured = configured;

  final PurchasesGateway _gateway;
  final bool Function() _configured;

  String? _loggedInAs;

  /// The uid last logged in, for tests.
  String? get currentUserId => _loggedInAs;

  /// Matches RevenueCat to [uid]; a null uid logs out. Safe to call on every
  /// auth event: repeats for the same user do nothing.
  Future<void> syncUser(String? uid) async {
    if (!_configured()) return;
    if (uid == null) return logOut();
    if (uid == _loggedInAs) return;
    try {
      await _gateway.logIn(uid);
      _loggedInAs = uid;
    } catch (_) {
      // Retried on the next auth event; the purchase flow also needs a uid.
    }
  }

  /// Logs out of RevenueCat. Skips an anonymous user (the SDK throws then).
  Future<void> logOut() async {
    if (!_configured()) return;
    _loggedInAs = null;
    try {
      if (await _gateway.isAnonymous()) return;
      await _gateway.logOut();
    } catch (_) {
      // Already anonymous or offline: nothing to clean up.
    }
  }
}
