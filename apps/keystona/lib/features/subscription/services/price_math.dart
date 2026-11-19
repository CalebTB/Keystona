import 'package:intl/intl.dart';

import '../models/subscription_state.dart';

/// Paywall arithmetic, from the two store prices (never typed in).
abstract final class PriceMath {
  /// "SAVE 33%": how much cheaper a year is than twelve months. 0 when the
  /// prices are unknown or yearly is not cheaper.
  static int savePercent({required double monthly, required double yearly}) {
    if (monthly <= 0 || yearly <= 0) return 0;
    final full = monthly * 12;
    if (yearly >= full) return 0;
    return ((1 - yearly / full) * 100).round();
  }

  /// The yearly price spread over twelve months, rounded to cents.
  static double perMonth(double yearly) =>
      yearly <= 0 ? 0 : (yearly / 12 * 100).round() / 100;

  /// "$6.67" in the store's currency.
  static String perMonthLabel(PaywallOffer offer, {String? locale}) {
    final format = NumberFormat.simpleCurrency(
      name: offer.currencyCode,
      locale: locale,
    );
    return format.format(perMonth(offer.yearlyAmount));
  }
}
