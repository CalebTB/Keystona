import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_state.freezed.dart';

/// Which plan the user picked on the paywall.
enum PlanChoice { yearly, monthly }

/// Where the subscription is billed (drives "Apple · App Store" and
/// "Manage in the App Store").
enum BillingStore { appStore, playStore, other }

/// What the store says about the user's subscription right now. Dates come
/// from RevenueCat, never from local arithmetic (Apple's "30 days" is a
/// calendar month).
@freezed
abstract class SubscriptionState with _$SubscriptionState {
  const SubscriptionState._();

  const factory SubscriptionState({
    /// The `Keystona Pro` entitlement is active.
    @Default(false) bool isPremium,

    /// The active entitlement is in its free trial.
    @Default(false) bool isTrial,

    /// Trial end (first charge) while on trial, otherwise the renewal or
    /// expiry date.
    DateTime? expiresAt,

    /// False once the user cancelled: the plan ends at [expiresAt].
    @Default(true) bool willRenew,

    /// Null when the product is not one of ours.
    PlanChoice? plan,
    @Default(BillingStore.other) BillingStore store,

    /// Store page for changing or cancelling; null when unknown.
    String? managementUrl,
  }) = _SubscriptionState;

  /// Not subscribed (also what the app sees while store setup is pending).
  static const SubscriptionState free = SubscriptionState();

  /// Whole days from [now] to [expiresAt], 0 when unknown or past.
  int daysLeft(DateTime now) {
    final end = expiresAt;
    if (end == null || !end.isAfter(now)) return 0;
    return end.difference(now).inDays;
  }
}

/// What the paywall and Plan screens price. Amounts come from the store
/// products; the strings are the store's own localised text.
@freezed
abstract class PaywallOffer with _$PaywallOffer {
  const PaywallOffer._();

  const factory PaywallOffer({
    /// False when no offering is loaded (no keys, offline, not set up).
    @Default(false) bool available,
    @Default('USD') String currencyCode,
    @Default(0) double yearlyAmount,
    @Default(0) double monthlyAmount,
    @Default('') String yearlyPriceString,
    @Default('') String monthlyPriceString,

    /// The Apple ID / Google account can still use the free trial.
    @Default(true) bool trialEligible,
  }) = _PaywallOffer;

  /// Nothing to sell yet.
  static const PaywallOffer unavailable = PaywallOffer();
}

/// What a purchase attempt did. Failures throw instead.
enum PurchaseOutcome { purchased, cancelled }

/// The store could not be reached or is not set up. The UI shows its generic
/// "try again" snackbar.
class SubscriptionUnavailableException implements Exception {
  const SubscriptionUnavailableException();
}

/// A store purchase failed for a reason worth showing (message is the
/// store's, never PII).
class PurchaseFailedException implements Exception {
  const PurchaseFailedException(this.message);
  final String message;

  @override
  String toString() => 'PurchaseFailedException($message)';
}
