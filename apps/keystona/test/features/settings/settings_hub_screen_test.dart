import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:keystona/core/widgets/offline_banner.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:keystona/features/settings/screens/settings_screen.dart';
import 'package:keystona/features/settings/widgets/hub/hub_account_card.dart';
import 'package:keystona/features/settings/widgets/hub/hub_skeleton.dart';
import 'package:keystona/features/settings/widgets/hub/settings_row.dart';

import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';
import '../../support/settings_screen_harness.dart';

Future<SettingsHarness> pumpHub(
  WidgetTester tester, {
  SettingsHarness? harness,
  TestViewport? viewport,
  double scale = 1.0,
}) async {
  final h = harness ?? SettingsHarness();
  await pumpScreen(
    tester,
    () => const SettingsScreen(),
    viewport: viewport ?? kViewports[1],
    textScale: scale,
    wrap: h.wrap,
  );
  await tester.pump();
  await tester.pump();
  return h;
}

void main() {
  testResponsive(
    'hub (free) lays out',
    () => const SettingsScreen(),
    wrap: SettingsHarness().wrap,
  );
  testResponsive(
    'hub (premium) lays out',
    () => const SettingsScreen(),
    wrap: SettingsHarness(
      premium: true,
      summary: SettingsFixtures.premiumYearly,
      store: SettingsFixtures.storePremiumYearly,
    ).wrap,
  );

  for (final offline in [true, false]) {
    testWidgets(
      offline
          ? 'offline: one banner at the top, full width'
          : 'online: no offline banner',
      (tester) async {
        final h = SettingsHarness();
        await pumpScreen(
          tester,
          () => const SettingsScreen(),
          viewport: kViewports[1],
          wrap: (app) => ProviderScope(
            retry: noAutomaticRetry,
            overrides: [
              ...h.overrides,
              isOnlineProvider.overrideWith((ref) => Stream.value(!offline)),
            ],
            child: app,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        if (!offline) {
          expect(find.byKey(OfflineBanner.boxKey), findsNothing);
          return;
        }
        expect(find.byKey(OfflineBanner.boxKey), findsOneWidget);
        expect(find.text('You’re offline'), findsOneWidget);
        expect(find.text('SAVING NEEDS A CONNECTION'), findsOneWidget);
        final r = tester.getRect(find.byKey(OfflineBanner.boxKey));
        expect(r.left, 0);
        expect(r.width, kViewports[1].size.width);
        expect(r.top, 0);
      },
    );
  }

  testWidgets(
    'the Home row never shows the fallback label before the address',
    (tester) async {
      // Audit 46: "Home · Built 1998" flashed, then became the address.
      await pumpHub(
        tester,
        harness: SettingsHarness(address: null, homeLoading: true),
      );
      expect(find.byType(HubRowSkeleton), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.text('Built 1998'), findsNothing);
    },
  );

  testWidgets('shows the kit rows and values, hides the deferred ones', (
    tester,
  ) async {
    await pumpHub(tester);
    expect(find.text('1428 Elm Hollow Ln'), findsWidgets);
    expect(find.text('Built 1998'), findsOneWidget);
    expect(find.text('5 off'), findsOneWidget);
    expect(find.text('12 docs · 340 MB'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Household'), findsNothing);
    expect(find.text('Appearance'), findsNothing);
    expect(find.text('Lock with Face ID'), findsNothing);
    expect(find.text('4 on · quiet at night'), findsNothing);
    expect(find.textContaining('1.0 (42)'), findsOneWidget);
  });

  testWidgets('free: Premium card with usage and the PREMIUM pill', (
    tester,
  ) async {
    await pumpHub(tester);
    expect(find.text('Keep the whole record with Premium'), findsOneWidget);
    expect(find.text('12 OF 25'), findsOneWidget);
    expect(find.text('See Premium'), findsOneWidget);
    expect(find.text('PREMIUM'), findsOneWidget);
  });

  testWidgets('premium and trial: no Premium card, no PREMIUM pill', (
    tester,
  ) async {
    await pumpHub(
      tester,
      harness: SettingsHarness(
        premium: true,
        summary: SettingsFixtures.trialDay4,
        store: SettingsFixtures.storeTrialDay4,
      ),
    );
    expect(find.text('Keep the whole record with Premium'), findsNothing);
    expect(find.text('PREMIUM'), findsNothing);
    expect(find.text('Free trial'), findsOneWidget);
  });

  testWidgets('chevrons sit at the right edge, values right-aligned', (
    tester,
  ) async {
    await pumpHub(tester);
    final screenWidth = tester.view.physicalSize.width;
    final reminders = find.ancestor(
      of: find.text('Turned-off reminders'),
      matching: find.byType(SettingsRow),
    );
    final rowRight = tester.getTopRight(reminders).dx;
    final chevron = find.descendant(
      of: reminders,
      matching: find.byIcon(CupertinoIcons.chevron_forward),
    );
    expect(tester.getTopRight(chevron).dx, lessThanOrEqualTo(rowRight));
    expect(rowRight - tester.getTopRight(chevron).dx, lessThan(32));
    expect(rowRight, lessThanOrEqualTo(screenWidth));
    final value = tester.getTopRight(find.text('5 off')).dx;
    expect(value, lessThanOrEqualTo(tester.getTopLeft(chevron).dx));
    expect(
      tester.getTopLeft(find.text('Turned-off reminders')).dx,
      lessThan(screenWidth / 2),
    );
  });

  testWidgets('storage row shows its value without a chevron', (tester) async {
    await pumpHub(tester);
    await tester.ensureVisible(find.text('Storage'));
    await tester.pump();
    final row = find.ancestor(
      of: find.text('Storage'),
      matching: find.byType(SettingsRow),
    );
    expect(
      find.descendant(
        of: row,
        matching: find.byIcon(CupertinoIcons.chevron_forward),
      ),
      findsNothing,
    );
  });

  testWidgets('every tappable row is at least 44 pt tall', (tester) async {
    await pumpHub(tester);
    for (final row in tester.widgetList<SettingsRow>(
      find.byType(SettingsRow),
    )) {
      final size = tester.getSize(find.byWidget(row));
      expect(size.height, greaterThanOrEqualTo(AuroraSizes.minTouch));
    }
  });

  testWidgets('account card: initial and email on the card', (tester) async {
    await pumpHub(tester);
    final card = find.byType(HubAccountCard);
    expect(find.descendant(of: card, matching: find.text('C')), findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('caleb@email.com')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('OWNER · 1428 ELM HOLLOW LN'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Restore purchases restores, syncs and says so', (tester) async {
    final h = await pumpHub(tester);
    await tester.ensureVisible(find.text('Restore purchases'));
    await tester.pump();
    await tester.tap(find.text('Restore purchases'));
    await tester.pump();
    await tester.pump();
    expect(h.subscription.restoreCalls, 1);
    expect(h.subscription.syncCalls, greaterThan(0));
    expect(find.text('Purchases restored'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Restore with nothing to restore says so', (tester) async {
    final h = SettingsHarness();
    h.subscription.restoreResult = false;
    await pumpHub(tester, harness: h);
    await tester.ensureVisible(find.text('Restore purchases'));
    await tester.pump();
    await tester.tap(find.text('Restore purchases'));
    await tester.pump();
    await tester.pump();
    expect(find.text('No purchases to restore'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a failed summary shows the retry line, not the card', (
    tester,
  ) async {
    final h = SettingsHarness();
    h.account.failWith = Exception('offline');
    await pumpHub(tester, harness: h);
    expect(find.text("Couldn't load your usage and plan."), findsOneWidget);
    expect(find.text('See Premium'), findsNothing);
  });
}
