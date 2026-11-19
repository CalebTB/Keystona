import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/services/paywall_text.dart';
import 'package:keystona/features/subscription/services/plan_details.dart';
import 'package:keystona/features/subscription/services/store_label.dart';
import 'package:flutter/foundation.dart';

import '../../support/settings_fixtures.dart';

void main() {
  final now = SettingsFixtures.today;

  group('PlanDetails: trial', () {
    final details = PlanDetails.from(
      SettingsFixtures.storeTrialDay4,
      SettingsFixtures.offer,
      now: now,
    );

    test('status line counts the days left from the store date', () {
      expect(details.statusLine, 'FREE TRIAL · 26 DAYS LEFT');
      expect(details.isTrial, isTrue);
    });

    test('price comes from the offering, with its cadence', () {
      expect(details.price, r'$79.99');
      expect(details.perLabel, 'a year');
    });

    test('rows: first charge, renewal, store, reminder 3 days before', () {
      final rows = {for (final r in details.rows) r.label: r.value};
      expect(rows['FIRST CHARGE'], 'Oct 31, 2026');
      expect(rows['THEN RENEWS'], 'Every Oct 31');
      expect(rows['PAID WITH'], 'Apple · App Store');
      expect(rows['REMINDER'], 'Oct 28, before you’re charged');
    });

    test('offers switch to monthly and cancel trial', () {
      expect(details.switchTarget, PlanChoice.monthly);
      expect(details.switchLabel, 'Switch to monthly');
      expect(details.cancelLabel, 'Cancel trial');
      expect(details.canCancel, isTrue);
      expect(details.manageLabel, 'Manage in the App Store');
    });

    test('footer says nothing is charged if cancelled in time', () {
      expect(
        details.footer,
        'CANCEL BEFORE OCT 31 AND YOU WON’T BE CHARGED · '
        'YOUR RECORDS STAY EITHER WAY',
      );
    });
  });

  group('PlanDetails: paid', () {
    final details = PlanDetails.from(
      SettingsFixtures.storePremiumYearly,
      SettingsFixtures.offer,
      now: now,
    );

    test('shows the renewal date, no first charge or reminder', () {
      expect(details.statusLine, 'RENEWS NOV 4, 2027');
      final labels = details.rows.map((r) => r.label);
      expect(labels, ['RENEWS', 'PAID WITH']);
      expect(details.cancelLabel, 'Cancel plan');
    });
  });

  group('PlanDetails: edge states', () {
    test('a cancelled plan ends, is not charged and cannot switch', () {
      final state = SettingsFixtures.storePremiumYearly.copyWith(
        willRenew: false,
      );
      final details = PlanDetails.from(state, SettingsFixtures.offer, now: now);
      expect(details.statusLine, 'ENDS NOV 4, 2027');
      expect(details.rows.first.label, 'ENDS');
      expect(details.switchTarget, isNull);
      expect(details.canCancel, isFalse);
      expect(details.footer, contains('WON’T BE CHARGED'));
    });

    test('monthly on Google Play switches to yearly and renews monthly', () {
      final state = SettingsFixtures.storeTrialDay4.copyWith(
        plan: PlanChoice.monthly,
        store: BillingStore.playStore,
      );
      final details = PlanDetails.from(state, SettingsFixtures.offer, now: now);
      expect(details.price, r'$9.99');
      expect(details.perLabel, 'a month');
      expect(details.switchLabel, 'Switch to yearly');
      expect(details.manageLabel, 'Manage in Google Play');
      final rows = {for (final r in details.rows) r.label: r.value};
      expect(rows['THEN RENEWS'], 'Every month');
      expect(rows['PAID WITH'], 'Google · Google Play');
    });

    test('no offering: no price line, nothing invented', () {
      final details = PlanDetails.from(
        SettingsFixtures.storeTrialDay4,
        PaywallOffer.unavailable,
        now: now,
      );
      expect(details.price, isNull);
    });
  });

  group('PaywallText', () {
    test('DAY 30 line per plan', () {
      expect(
        PaywallText.charge(SettingsFixtures.offer, PlanChoice.yearly),
        r'$79.99 for the year',
      );
      expect(
        PaywallText.charge(SettingsFixtures.offer, PlanChoice.monthly),
        r'$9.99, then monthly',
      );
    });

    test('fine print drops the trial when the account used it', () {
      final eligible = PaywallText.finePrint(
        SettingsFixtures.offer,
        PlanChoice.yearly,
        store: 'App Store',
      );
      expect(
        eligible,
        startsWith(r'Free for 30 days, then $79.99 a year. Cancel in the App '
            'Store'),
      );
      final used = PaywallText.finePrint(
        SettingsFixtures.offer.copyWith(trialEligible: false),
        PlanChoice.monthly,
        store: 'Google Play',
      );
      expect(used, r'$9.99 a month. Cancel in the Google Play any time.');
    });

    test('sheet fine print quotes the offering, or nothing', () {
      expect(
        PaywallText.sheetFinePrint(SettingsFixtures.offer),
        r'30 DAYS FREE · THEN $79.99 A YEAR · CANCEL ANY TIME',
      );
      expect(PaywallText.sheetFinePrint(PaywallOffer.unavailable), isNull);
    });

    test('save percent comes from the two prices', () {
      expect(PaywallText.savePercent(SettingsFixtures.offer), 33);
    });
  });

  test('StoreLabel names the store of the platform', () {
    expect(StoreLabel.forPlatform(TargetPlatform.iOS), 'App Store');
    expect(StoreLabel.forPlatform(TargetPlatform.android), 'Google Play');
  });
}
