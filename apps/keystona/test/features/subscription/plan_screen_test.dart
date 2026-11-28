import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/providers/subscription_provider.dart';
import 'package:keystona/features/subscription/screens/plan_screen.dart';
import 'package:keystona/features/subscription/widgets/plan/plan_usage_meter.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';
import 'subscription_test_support.dart';

const _width = 390.0;

PlanScreen _screen() => PlanScreen(clock: () => SettingsFixtures.today);

void main() {
  group('layout', () {
    testResponsive(
      'free plan',
      _screen,
      wrap: scopeWith(subscriptionOverrides()),
    );
    testResponsive(
      'trial',
      _screen,
      wrap: scopeWith(
        subscriptionOverrides(subscription: SubFixtures.storeTrial()),
      ),
    );
    testResponsive(
      'paid yearly',
      _screen,
      wrap: scopeWith(
        subscriptionOverrides(
          subscription: FakeSubscriptionRepository(
            state: SettingsFixtures.storePremiumYearly,
          ),
        ),
      ),
    );
  });

  group('premium from the account (no store subscription)', () {
    testWidgets('a server-premium account sees the premium body, not Free', (
      t,
    ) async {
      // Audit 43: dev@keystona.app is premium on the server, the store says
      // free, and Plan showed meters and "See Premium".
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(
          trial: const TrialStatus(subscriptionTier: 'premium'),
        ),
      );
      expect(find.text('★ PREMIUM'), findsOneWidget);
      expect(find.text('ACTIVE ON YOUR ACCOUNT'), findsOneWidget);
      expect(find.text('What you\'re using'), findsNothing);
      expect(find.text('See Premium'), findsNothing);
      // Nothing invented: no renewal date, no store, no manage link.
      expect(find.textContaining('RENEWS'), findsNothing);
      expect(find.text('PAID WITH'), findsNothing);
      expect(find.textContaining('Manage'), findsNothing);
    });
  });

  group('free', () {
    testWidgets(
      'meters carry words with colour: 12 of 25, 2 of 2 at limit, 8 of 10',
      (t) async {
        await pumpScoped(t, _screen(), overrides: subscriptionOverrides());
        expect(find.text('Your plan'), findsOneWidget);
        expect(find.text('FREE'), findsOneWidget);
        expect(find.text('SINCE JUN 2026'), findsOneWidget);
        expect(find.text('What you\'re using'), findsOneWidget);
        expect(find.text('12 OF 25'), findsOneWidget);
        expect(find.text('2 OF 2 · AT LIMIT'), findsOneWidget);
        expect(find.text('8 OF 10'), findsOneWidget);
        expect(find.text('PREMIUM ONLY'), findsOneWidget);
        expect(find.byType(PlanUsageMeter), findsNWidgets(4));
        expect(find.text('Try Premium free for 30 days'), findsOneWidget);
        expect(
          find.text("You're at the project limit — Premium lifts every cap."),
          findsOneWidget,
        );
      },
    );

    testWidgets('the storyboard-only Free/Premium toggle is not shipped', (
      t,
    ) async {
      await pumpScoped(t, _screen(), overrides: subscriptionOverrides());
      expect(find.textContaining('STORYBOARD'), findsNothing);
    });

    testWidgets('not at any limit: no limit line', (t) async {
      final account = FakeAccountRepository(
        SettingsFixtures.free.copyWith(projectsCount: 1),
      );
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(account: account),
      );
      expect(find.textContaining('limit —'), findsNothing);
      expect(find.text('1 OF 2'), findsOneWidget);
    });

    testWidgets('documents at the cap name documents', (t) async {
      final account = FakeAccountRepository(
        SettingsFixtures.free.copyWith(projectsCount: 0, documentsCount: 25),
      );
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(account: account),
      );
      expect(find.text('25 OF 25 · AT LIMIT'), findsOneWidget);
      expect(
        find.text("You're at the document limit — Premium lifts every cap."),
        findsOneWidget,
      );
    });

    testWidgets('trial used: the button says See Premium, not the free month', (
      t,
    ) async {
      final repo = FakeSubscriptionRepository(
        offerValue: SettingsFixtures.offer.copyWith(trialEligible: false),
      );
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      expect(find.text('Try Premium free for 30 days'), findsNothing);
      expect(find.text('See Premium'), findsOneWidget);
    });

    testWidgets('the call to action opens the paywall', (t) async {
      await pumpRouted(t, _screen(), overrides: subscriptionOverrides());
      await t.tap(find.text('Try Premium free for 30 days'));
      await t.pumpAndSettle();
      expect(find.text('premium route'), findsOneWidget);
    });

    testWidgets(
      'positions: values at the right edge, names at the left, button full width',
      (t) async {
        await pumpScoped(t, _screen(), overrides: subscriptionOverrides());
        expect(t.getTopLeft(find.text('Projects')).dx, lessThan(_width * 0.2));
        expect(
          t.getTopRight(find.text('2 OF 2 · AT LIMIT')).dx,
          greaterThan(_width * 0.8),
        );
        expect(t.getTopRight(find.text('FREE')).dx, lessThan(_width * 0.3));
        expect(
          t.getTopRight(find.text('SINCE JUN 2026')).dx,
          greaterThan(_width * 0.8),
        );
        final cta = find.widgetWithText(
          PrimaryButton,
          'Try Premium free for 30 days',
        );
        expect(t.getSize(cta).width, greaterThan(_width * 0.8));
        expect(t.getTopLeft(find.text('Settings')).dx, lessThan(_width * 0.2));
      },
    );

    testWidgets('a summary failure shows a retry', (t) async {
      final account = FakeAccountRepository()..failWith = StateError('down');
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(account: account),
      );
      expect(find.text("Couldn't load your plan."), findsOneWidget);
      account.failWith = null;
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.text('Your plan'), findsOneWidget);
      expect(find.text('12 OF 25'), findsOneWidget);
    });
  });

  group('trial', () {
    Future<FakeSubscriptionRepository> open(WidgetTester t) async {
      final repo = SubFixtures.storeTrial();
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(subscription: repo),
      );
      return repo;
    }

    testWidgets('card shows the days left, price and billing rows', (t) async {
      await open(t);
      expect(find.text('FREE TRIAL · 26 DAYS LEFT'), findsOneWidget);
      expect(find.text(r'$79.99'), findsOneWidget);
      expect(find.text('FIRST CHARGE'), findsOneWidget);
      expect(find.text('THEN RENEWS'), findsOneWidget);
      expect(find.text('PAID WITH'), findsOneWidget);
      expect(find.text('Apple · App Store'), findsOneWidget);
      expect(find.text('REMINDER'), findsOneWidget);
      expect(find.text('Try Premium free for 30 days'), findsNothing);
      expect(find.text('12 OF 25'), findsNothing);
    });

    testWidgets('Manage and Cancel trial both open the store page', (t) async {
      final repo = await open(t);
      await t.ensureVisible(find.text('Manage in the App Store'));
      await t.tap(find.text('Manage in the App Store'));
      await t.pumpAndSettle();
      expect(repo.manageCalls, 1);
      await t.ensureVisible(find.text('Cancel trial'));
      await t.tap(find.text('Cancel trial'));
      await t.pumpAndSettle();
      expect(repo.manageCalls, 2);
    });

    testWidgets('a store failure on Manage is a calm snackbar', (t) async {
      final repo = await open(t);
      repo.failWith = const SubscriptionUnavailableException();
      await t.ensureVisible(find.text('Manage in the App Store'));
      await t.tap(find.text('Manage in the App Store'));
      await t.pumpAndSettle();
      expect(
        find.text("Couldn't open the store. Try again in a moment."),
        findsOneWidget,
      );
    });

    testWidgets('Switch to monthly confirms, then buys the monthly plan', (
      t,
    ) async {
      final repo = await open(t);
      await t.ensureVisible(find.text('Switch to monthly'));
      await t.tap(find.text('Switch to monthly'));
      await t.pumpAndSettle();
      expect(find.text('Switch plans?'), findsOneWidget);
      expect(repo.purchases, isEmpty);
      await t.tap(find.text('Switch'));
      await t.pumpAndSettle();
      expect(repo.purchases, [PlanChoice.monthly]);
    });

    testWidgets('declining the switch buys nothing', (t) async {
      final repo = await open(t);
      await t.ensureVisible(find.text('Switch to monthly'));
      await t.tap(find.text('Switch to monthly'));
      await t.pumpAndSettle();
      await t.tap(find.text('Keep my plan'));
      await t.pumpAndSettle();
      expect(repo.purchases, isEmpty);
    });

    testWidgets('positions: switch at the left edge, cancel at the right', (
      t,
    ) async {
      await open(t);
      await t.ensureVisible(find.text('Cancel trial'));
      expect(
        t.getTopLeft(find.text('Switch to monthly')).dx,
        lessThan(_width * 0.2),
      );
      expect(
        t.getTopRight(find.text('Cancel trial')).dx,
        greaterThan(_width * 0.8),
      );
    });
  });

  group('paid', () {
    testWidgets('renewal date, no trial rows, Cancel plan', (t) async {
      await pumpScoped(
        t,
        _screen(),
        overrides: subscriptionOverrides(
          subscription: FakeSubscriptionRepository(
            state: SettingsFixtures.storePremiumYearly,
          ),
        ),
      );
      expect(find.text('RENEWS NOV 4, 2027'), findsOneWidget);
      expect(find.text('FIRST CHARGE'), findsNothing);
      expect(find.text('REMINDER'), findsNothing);
      expect(find.text('Cancel plan'), findsOneWidget);
    });
  });
}
