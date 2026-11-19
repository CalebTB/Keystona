import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/services/price_math.dart';
import 'package:keystona/features/subscription/subscription_copy.dart';

import '../../support/settings_fixtures.dart';

void main() {
  group('PriceMath', () {
    test(r'$79.99 a year vs $9.99 a month saves 33 percent', () {
      expect(PriceMath.savePercent(monthly: 9.99, yearly: 79.99), 33);
      expect(SubscriptionCopy.savePill(33), 'SAVE 33%');
    });

    test(r'a year spreads to $6.67 a month', () {
      expect(PriceMath.perMonth(79.99), 6.67);
      expect(PriceMath.perMonthLabel(SettingsFixtures.offer, locale: 'en_US'),
          r'$6.67');
      expect(SubscriptionCopy.perMonthBilledOnce(r'$6.67'),
          r'$6.67 A MONTH · BILLED ONCE');
    });

    test('no saving when yearly is not cheaper or prices are unknown', () {
      expect(PriceMath.savePercent(monthly: 9.99, yearly: 120), 0);
      expect(PriceMath.savePercent(monthly: 0, yearly: 79.99), 0);
      expect(PriceMath.perMonth(0), 0);
    });
  });

  group('SubscriptionState', () {
    test('days left come from the store date', () {
      final state = SettingsFixtures.storeTrialDay4;
      expect(state.daysLeft(SettingsFixtures.today), 26);
      expect(SubscriptionCopy.trialDaysLeft(26), 'FREE TRIAL · 26 DAYS LEFT');
      expect(SubscriptionCopy.trialDaysLeft(1), 'FREE TRIAL · 1 DAY LEFT');
    });

    test('free has no days and no plan', () {
      expect(SubscriptionState.free.daysLeft(SettingsFixtures.today), 0);
      expect(SubscriptionState.free.isPremium, isFalse);
    });
  });
}
