import '../../subscription/models/subscription_state.dart';
import '../../subscription/services/price_math.dart';
import 'onboarding_models.dart';
import '../../../core/theme/aurora_product_rules.dart';

/// Plans and prices shown on OnbTrial. Every price comes from the store
/// offering ([PaywallOffer]); nothing is typed here.
abstract final class OnbPlans {
  /// Length of the free trial in days.
  static final int trialDays = AuroraProductRules.trialLength.inDays;

  /// The day the trial ends. Calendar days, not 24-hour blocks, so a daylight
  /// saving change cannot shift the date.
  static DateTime trialEnd(DateTime start) =>
      DateTime(start.year, start.month, start.day + trialDays);

  /// Store price of [plan], empty while the offering is not loaded.
  static String price(OnbPlan plan, PaywallOffer offer) =>
      plan == OnbPlan.yearly
      ? offer.yearlyPriceString
      : offer.monthlyPriceString;

  /// `$6.67 a month` for the yearly card; empty without an offering.
  static String yearlyPerMonth(PaywallOffer offer) => offer.available
      ? '${PriceMath.perMonthLabel(offer)} a month'
      : '';

  /// The "Save 33%" badge; null when yearly is not cheaper.
  static String? saveBadge(PaywallOffer offer) {
    final percent = PriceMath.savePercent(
      monthly: offer.monthlyAmount,
      yearly: offer.yearlyAmount,
    );
    return percent == 0 ? null : 'Save $percent%';
  }

  static String finePrint(OnbPlan plan, String endDate, PaywallOffer offer) {
    final amount = price(plan, offer);
    final cadence = plan == OnbPlan.yearly ? 'a year' : 'a month';
    final then = amount.isEmpty ? '' : ', then $amount $cadence';
    return 'Free until $endDate$then. '
        'We remind you 3 days before. Cancel in the App Store any time.';
  }
}
