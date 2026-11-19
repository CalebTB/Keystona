import '../models/subscription_state.dart';
import '../subscription_copy.dart';
import 'price_math.dart';

/// The paywall's price lines, built from the store offering. Nothing here is
/// a typed price.
abstract final class PaywallText {
  /// The store's price string for [plan].
  static String price(PaywallOffer offer, PlanChoice plan) =>
      plan == PlanChoice.yearly
      ? offer.yearlyPriceString
      : offer.monthlyPriceString;

  /// DAY 30 line of the timeline.
  static String charge(PaywallOffer offer, PlanChoice plan) =>
      plan == PlanChoice.yearly
      ? SubscriptionCopy.chargeYearly(offer.yearlyPriceString)
      : SubscriptionCopy.chargeMonthly(offer.monthlyPriceString);

  /// Fine print under the call to action.
  static String finePrint(
    PaywallOffer offer,
    PlanChoice plan, {
    required String store,
  }) {
    final yearly = plan == PlanChoice.yearly;
    final amount = price(offer, plan);
    return offer.trialEligible
        ? SubscriptionCopy.finePrintTrial(
            price: amount,
            yearly: yearly,
            store: store,
          )
        : SubscriptionCopy.finePrintNoTrial(
            price: amount,
            yearly: yearly,
            store: store,
          );
  }

  /// "SAVE 33%" percent, 0 when yearly is not cheaper.
  static int savePercent(PaywallOffer offer) => PriceMath.savePercent(
    monthly: offer.monthlyAmount,
    yearly: offer.yearlyAmount,
  );

  /// Mono line under the upgrade sheet's call to action; null when there is
  /// no offering to quote.
  static String? sheetFinePrint(PaywallOffer offer) {
    if (!offer.available || offer.yearlyPriceString.isEmpty) return null;
    return offer.trialEligible
        ? SubscriptionCopy.sheetFineTrial(offer.yearlyPriceString, yearly: true)
        : SubscriptionCopy.sheetFineNoTrial(
            offer.yearlyPriceString,
            yearly: true,
          );
  }
}
