import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/screens/premium_screen.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';
import 'subscription_test_support.dart';

const _viewport = TestViewport('phone 390x844', Size(390, 844));

void main() {
  group('layout', () {
    testResponsive(
      'paywall with the free-trial offer',
      () => const PremiumScreen(),
      wrap: scopeWith(subscriptionOverrides()),
    );
    testResponsive(
      'paywall when the store is not set up',
      () => const PremiumScreen(),
      wrap: scopeWith(
        subscriptionOverrides(
          subscription: FakeSubscriptionRepository(
            offerValue: PaywallOffer.unavailable,
          ),
        ),
      ),
    );
  });

  group('content', () {
    testWidgets(
      'prices, SAVE %, per-month and the timeline come from the offer',
      (t) async {
        await pumpScoped(
          t,
          const PremiumScreen(),
          overrides: subscriptionOverrides(),
        );
        expect(find.text('Keep the whole record.'), findsOneWidget);
        expect(find.text(r'$79.99'), findsOneWidget);
        expect(find.text(r'$9.99'), findsOneWidget);
        expect(find.text('SAVE 33%'), findsOneWidget);
        expect(find.text(r'$6.67 A MONTH · BILLED ONCE'), findsOneWidget);
        expect(find.text('CANCEL ANY TIME'), findsOneWidget);
        expect(find.text('TODAY'), findsOneWidget);
        expect(find.text('DAY 27'), findsOneWidget);
        expect(find.text(r'$79.99 for the year'), findsOneWidget);
        expect(find.text('Start my free month'), findsOneWidget);
      },
    );

    testWidgets('choosing monthly changes the charge line and the fine print', (
      t,
    ) async {
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(),
      );
      await t.ensureVisible(find.text('Monthly'));
      await t.pumpAndSettle();
      await t.tap(find.text('Monthly'));
      await t.pumpAndSettle();
      expect(find.text(r'$9.99, then monthly'), findsOneWidget);
      expect(find.textContaining(r'then $9.99 a month'), findsOneWidget);
    });

    testWidgets('trial already used: no timeline, button says Subscribe', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository(
        offerValue: SettingsFixtures.offer.copyWith(trialEligible: false),
      );
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      expect(find.text('TODAY'), findsNothing);
      expect(find.text('Start my free month'), findsNothing);
      expect(find.text('Subscribe'), findsOneWidget);
      expect(find.textContaining('Free for 30 days'), findsNothing);
    });

    testWidgets('no store keys: a calm message, no prices, no crash', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository(
        offerValue: PaywallOffer.unavailable,
      );
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      expect(find.text("Premium isn't available yet"), findsOneWidget);
      expect(find.text('Start my free month'), findsNothing);
      expect(find.textContaining(r'$'), findsNothing);
    });

    testWidgets('already Premium: no purchase button, a link to the plan', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository(
        state: SettingsFixtures.storePremiumYearly,
      );
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      expect(find.text('You have Premium'), findsOneWidget);
      expect(find.text('Start my free month'), findsNothing);
    });

    testWidgets('the offering failing shows a retry, not a crash', (t) async {
      final repo = FakeSubscriptionRepository()..failWith = StateError('down');
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      expect(find.text("Couldn't load Premium plans."), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('positions', () {
    testWidgets('close at the top left, Restore at the top right', (t) async {
      await pumpScoped(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(),
      );
      final close = t.getTopLeft(find.byIcon(Icons.close_rounded));
      final restore = t.getTopRight(find.text('Restore'));
      expect(close.dx, lessThan(_viewport.size.width * 0.15));
      expect(restore.dx, greaterThan(_viewport.size.width * 0.85));
      expect((close.dy - restore.dy).abs(), lessThan(24));
    });

    testWidgets(
      'the call to action is full width, the price sits at the right',
      (t) async {
        await pumpScoped(
          t,
          const PremiumScreen(),
          overrides: subscriptionOverrides(),
        );
        final cta = find.widgetWithText(PrimaryButton, 'Start my free month');
        await t.ensureVisible(cta);
        await t.pumpAndSettle();
        expect(t.getSize(cta).width, greaterThan(_viewport.size.width * 0.8));
        expect(
          t.getTopRight(find.text(r'$79.99')).dx,
          greaterThan(_viewport.size.width * 0.85),
        );
        expect(
          t.getTopLeft(find.text('Yearly')).dx,
          lessThan(_viewport.size.width * 0.3),
        );
      },
    );
  });

  group('purchase and restore', () {
    testWidgets('buy: purchases the chosen plan, then shows Premium is on', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository();
      await pumpRouted(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      await t.ensureVisible(find.text('Monthly'));
      await t.pumpAndSettle();
      await t.tap(find.text('Monthly'));
      await t.pumpAndSettle();
      final cta = find.text('Start my free month');
      await t.ensureVisible(cta);
      await t.pumpAndSettle();
      await t.tap(cta);
      await t.pumpAndSettle();
      expect(repo.purchases, [PlanChoice.monthly]);
      expect(repo.syncCalls, 1);
      // The server-confirmed state flipped: the unlock screen replaces the
      // paywall (D12) instead of closing it.
      expect(find.text('PREMIUM IS ON'), findsOneWidget);
      expect(find.text('Keep the whole record.'), findsNothing);
      expect(find.text('settings route'), findsNothing);
    });

    testWidgets('cancelling the store sheet shows nothing and stays put', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository()
        ..purchaseOutcome = PurchaseOutcome.cancelled;
      await pumpRouted(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      final cta = find.text('Start my free month');
      await t.ensureVisible(cta);
      await t.pumpAndSettle();
      await t.tap(cta);
      await t.pumpAndSettle();
      expect(find.text('Keep the whole record.'), findsOneWidget);
      expect(find.text("Couldn't complete the purchase"), findsNothing);
      expect(find.text('The store is not available right now'), findsNothing);
    });

    testWidgets('a failed purchase says so and stays put', (t) async {
      final repo = FakeSubscriptionRepository();
      await pumpRouted(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      repo.failWith = const PurchaseFailedException('Card declined');
      final cta = find.text('Start my free month');
      await t.ensureVisible(cta);
      await t.pumpAndSettle();
      await t.tap(cta);
      await t.pumpAndSettle();
      expect(find.text("Couldn't complete the purchase"), findsOneWidget);
      expect(find.text('Card declined'), findsOneWidget);
      expect(find.text('Keep the whole record.'), findsOneWidget);
    });

    testWidgets(
      'Restore: success waits for the server, nothing found says so',
      (t) async {
        final repo = FakeSubscriptionRepository()..restoreResult = false;
        await pumpRouted(
          t,
          const PremiumScreen(),
          overrides: subscriptionOverrides(subscription: repo),
        );
        await t.tap(find.text('Restore'));
        await t.pumpAndSettle();
        expect(find.text('No purchases to restore'), findsOneWidget);
        expect(repo.restoreCalls, 1);

        repo.restoreResult = true;
        await t.pump(const Duration(seconds: 10));
        await t.tap(find.text('Restore'));
        await t.pumpAndSettle();
        expect(repo.restoreCalls, 2);
        expect(repo.syncCalls, 1);
        // The store answered but the server state is still free: no unlock yet.
        expect(find.text('PREMIUM IS ON'), findsNothing);
        expect(find.text('Keep the whole record.'), findsOneWidget);
        repo.emit(SettingsFixtures.storeTrialDay4);
        await t.pumpAndSettle();
        expect(find.text('PREMIUM IS ON'), findsOneWidget);
      },
    );

    testWidgets('opening an account that is already Premium plays nothing', (
      t,
    ) async {
      await pumpRouted(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(
          subscription: FakeSubscriptionRepository(
            state: SettingsFixtures.storeTrialDay4,
          ),
        ),
      );
      expect(find.text('PREMIUM IS ON'), findsNothing);
      expect(find.text('You have Premium'), findsOneWidget);
    });

    testWidgets('the close button leaves the paywall', (t) async {
      await pumpRouted(
        t,
        const PremiumScreen(),
        overrides: subscriptionOverrides(),
      );
      await t.tap(find.byIcon(Icons.close_rounded));
      await t.pumpAndSettle();
      expect(find.text('settings route'), findsOneWidget);
    });
  });
}
