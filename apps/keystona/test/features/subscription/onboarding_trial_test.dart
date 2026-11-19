import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/onboarding/models/onb_plans.dart';
import 'package:keystona/features/onboarding/models/onboarding_models.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/services/revenuecat_trial_starter.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/settings_fixtures.dart';

void main() {
  group('RevenueCatTrialStarter', () {
    test('buys the plan the person chose and reports it started', () async {
      final repo = FakeSubscriptionRepository();
      final started = await RevenueCatTrialStarter(repo).startTrial(
        OnbPlan.monthly,
      );
      expect(started, isTrue);
      expect(repo.purchases, [PlanChoice.monthly]);
      expect(repo.syncCalls, 1);
    });

    test('a closed store sheet is "not started", not an error', () async {
      final repo = FakeSubscriptionRepository()
        ..purchaseOutcome = PurchaseOutcome.cancelled;
      expect(
        await RevenueCatTrialStarter(repo).startTrial(OnbPlan.yearly),
        isFalse,
      );
    });

    test('no store: it throws so the screen shows its retry message', () async {
      final repo = FakeSubscriptionRepository()
        ..failWith = const SubscriptionUnavailableException();
      expect(
        RevenueCatTrialStarter(repo).startTrial(OnbPlan.yearly),
        throwsA(isA<SubscriptionUnavailableException>()),
      );
    });
  });

  group('OnbPlans prices come from the offering', () {
    const offer = SettingsFixtures.offer;

    test('prices, per-month and the save badge', () {
      expect(OnbPlans.price(OnbPlan.yearly, offer), r'$79.99');
      expect(OnbPlans.price(OnbPlan.monthly, offer), r'$9.99');
      expect(OnbPlans.yearlyPerMonth(offer), r'$6.67 a month');
      expect(OnbPlans.saveBadge(offer), 'Save 33%');
    });

    test('fine print quotes the chosen plan', () {
      expect(
        OnbPlans.finePrint(OnbPlan.yearly, 'Nov 4', offer),
        r'Free until Nov 4, then $79.99 a year. We remind you 3 days before. '
        'Cancel in the App Store any time.',
      );
      expect(
        OnbPlans.finePrint(OnbPlan.monthly, 'Nov 4', offer),
        contains(r'then $9.99 a month'),
      );
    });

    test('no offering: no invented prices', () {
      const none = PaywallOffer.unavailable;
      expect(OnbPlans.price(OnbPlan.yearly, none), isEmpty);
      expect(OnbPlans.yearlyPerMonth(none), isEmpty);
      expect(OnbPlans.saveBadge(none), isNull);
      expect(OnbPlans.finePrint(OnbPlan.yearly, 'Nov 4', none),
          startsWith('Free until Nov 4. We remind you'));
    });
  });
}
