import 'package:intl/intl.dart';

import '../models/subscription_state.dart';
import '../subscription_copy.dart';
import '../../../core/theme/aurora_product_rules.dart';

/// One label and value line on the Plan card.
class PlanRow {
  const PlanRow(this.label, this.value);

  final String label;
  final String value;
}

/// What the Plan screen prints for a subscribed user, derived from the store
/// state and the offering. Dates come from the store, never from arithmetic
/// on the purchase day (the one exception is the reminder, which is a fixed
/// number of days before the first charge).
class PlanDetails {
  const PlanDetails({
    required this.isTrial,
    required this.willRenew,
    required this.statusLine,
    required this.price,
    required this.perLabel,
    required this.rows,
    required this.footer,
    required this.store,
    this.switchTarget,
  });

  final bool isTrial;
  final bool willRenew;

  /// `FREE TRIAL · 26 DAYS LEFT` or `RENEWS NOV 4, 2027`.
  final String statusLine;

  /// The store's price string, null when the offering is unavailable.
  final String? price;

  /// `a year` or `a month`.
  final String perLabel;
  final List<PlanRow> rows;
  final String footer;
  final BillingStore store;

  /// The plan "Switch to ..." moves to; null when switching is not offered.
  final PlanChoice? switchTarget;

  bool get canCancel => willRenew;

  /// Premium that comes from the account (the server tier or a trial on the
  /// profile), not from a store subscription: no price, dates or billing
  /// rows, because none are known. [trialDaysLeft] is set for a profile trial.
  factory PlanDetails.account({int? trialDaysLeft}) => PlanDetails(
    isTrial: trialDaysLeft != null,
    willRenew: false,
    statusLine: trialDaysLeft == null
        ? SubscriptionCopy.planAccountStatus
        : SubscriptionCopy.trialDaysLeft(trialDaysLeft),
    price: null,
    perLabel: '',
    rows: const [],
    footer: SubscriptionCopy.planAccountFooter,
    store: BillingStore.other,
  );

  factory PlanDetails.from(
    SubscriptionState state,
    PaywallOffer offer, {
    required DateTime now,
  }) {
    final end = state.expiresAt;
    final yearly = state.plan == PlanChoice.yearly;
    final full = end == null ? null : DateFormat.yMMMd().format(end);
    final short = end == null ? null : DateFormat.MMMd().format(end);

    String? price;
    if (offer.available && state.plan != null) {
      price = yearly ? offer.yearlyPriceString : offer.monthlyPriceString;
      if (price.isEmpty) price = null;
    }

    final status = state.isTrial
        ? SubscriptionCopy.trialDaysLeft(state.daysLeft(now))
        : full == null
        ? ''
        : SubscriptionCopy.planRenewsOn(full, renews: state.willRenew);

    final rows = <PlanRow>[];
    if (full != null && short != null) {
      if (!state.willRenew) {
        rows.add(PlanRow(SubscriptionCopy.planEndsLabel, full));
      } else if (state.isTrial) {
        rows
          ..add(PlanRow(SubscriptionCopy.planFirstCharge, full))
          ..add(
            PlanRow(
              SubscriptionCopy.planThenRenews,
              yearly
                  ? SubscriptionCopy.planEvery(short)
                  : SubscriptionCopy.planEveryMonth,
            ),
          );
      } else {
        rows.add(PlanRow(SubscriptionCopy.planRenewsLabel, full));
      }
    }
    rows.add(PlanRow(SubscriptionCopy.planPaidWith, _storeName(state.store)));
    if (state.isTrial && state.willRenew && end != null) {
      final reminder = end.subtract(AuroraProductRules.trialReminderLead);
      rows.add(
        PlanRow(
          SubscriptionCopy.planReminder,
          SubscriptionCopy.planReminderValue(
            DateFormat.MMMd().format(reminder),
          ),
        ),
      );
    }

    final footer = !state.willRenew
        ? SubscriptionCopy.planCancelledFooter
        : state.isTrial && short != null
        ? SubscriptionCopy.planTrialFooter(short)
        : SubscriptionCopy.planPremiumFooter;

    return PlanDetails(
      isTrial: state.isTrial,
      willRenew: state.willRenew,
      statusLine: status,
      price: price,
      perLabel: yearly
          ? SubscriptionCopy.planPerYear
          : SubscriptionCopy.planPerMonth,
      rows: rows,
      footer: footer,
      store: state.store,
      switchTarget: state.willRenew && state.plan != null
          ? (yearly ? PlanChoice.monthly : PlanChoice.yearly)
          : null,
    );
  }

  static String _storeName(BillingStore store) => switch (store) {
    BillingStore.appStore => SubscriptionCopy.planPaidAppStore,
    BillingStore.playStore => SubscriptionCopy.planPaidPlayStore,
    BillingStore.other => SubscriptionCopy.planPaidOther,
  };

  /// "Manage in the App Store" for the store this plan is billed through.
  String get manageLabel => switch (store) {
    BillingStore.appStore => SubscriptionCopy.planManageApple,
    BillingStore.playStore => SubscriptionCopy.planManagePlay,
    BillingStore.other => SubscriptionCopy.planManageOther,
  };

  String get cancelLabel => isTrial
      ? SubscriptionCopy.planCancelTrial
      : SubscriptionCopy.planCancelPlan;

  String? get switchLabel => switchTarget == null
      ? null
      : switchTarget == PlanChoice.monthly
      ? SubscriptionCopy.planSwitchMonthly
      : SubscriptionCopy.planSwitchYearly;
}
