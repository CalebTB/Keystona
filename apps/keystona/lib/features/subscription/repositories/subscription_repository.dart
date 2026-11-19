import '../models/subscription_state.dart';

/// The store side of Premium. Screens and providers depend on this interface
/// only; tests override it with `FakeSubscriptionRepository`.
///
/// Works without store keys: [watch] stays on [SubscriptionState.free],
/// [offer] is unavailable and [purchase] throws
/// [SubscriptionUnavailableException].
abstract interface class SubscriptionRepository {
  /// The current state, then every change (purchase, renewal, cancel).
  Stream<SubscriptionState> watch();

  /// Prices and trial eligibility for the paywall.
  Future<PaywallOffer> offer();

  /// Buys [plan]. A cancelled sheet returns [PurchaseOutcome.cancelled]; any
  /// other failure throws [PurchaseFailedException]. Calls [syncServer] on
  /// success.
  Future<PurchaseOutcome> purchase(PlanChoice plan);

  /// Restores purchases; true when Premium is active afterwards. Calls
  /// [syncServer] when it is.
  Future<bool> restore();

  /// Opens the store's subscription page (change, cancel).
  Future<void> manage();

  /// Tells the server to re-read the subscription (`sync-subscription`).
  /// Best effort: returns false, never throws, when RevenueCat is not
  /// configured server-side (503) or the call fails.
  Future<bool> syncServer();

  /// Whether the user can still start the free trial.
  Future<bool> trialEligible();
}
