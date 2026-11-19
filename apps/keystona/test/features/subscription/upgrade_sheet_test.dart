import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/upgrade_sheet.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';
import 'subscription_test_support.dart';

const _width = 390.0;

/// A screen with one button that opens the sheet for [config].
class _Opener extends StatelessWidget {
  const _Opener({required this.config, this.items});

  final UpgradeSheetConfig config;
  final List<UpgradeSheetItem>? items;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () =>
            UpgradeSheet.show(context, config: config, items: items),
        child: const Text('open'),
      ),
    ),
  );
}

Future<void> _open(WidgetTester t) async {
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  final config = ProjectsCopy.limitSheet;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('shape (kit TierLimit)', () {
    testWidgets('eyebrow, headline, body, coral button, fine print, Not now', (
      t,
    ) async {
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await _open(t);
      expect(find.text('FREE PLAN · 2 OF 2 PROJECTS'), findsOneWidget);
      expect(find.text('You already have 2 projects'), findsOneWidget);
      expect(find.text(config.body), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, config.ctaLabel), findsOneWidget);
      expect(
        find.text('30 DAYS FREE · THEN \$79.99 A YEAR · CANCEL ANY TIME'),
        findsOneWidget,
      );
      expect(find.text('Not now'), findsOneWidget);
      // The old bullet list is gone.
      expect(find.text('WITH PREMIUM, YOU GET'), findsNothing);
    });

    testWidgets('project copy never says finished projects are free', (
      t,
    ) async {
      expect(config.body.toLowerCase(), isNot(contains("don't count")));
      expect(config.body.toLowerCase(), isNot(contains('don’t count')));
      expect(config.body, contains('finished ones included'));
    });

    testWidgets('no offering: the fine print line is simply absent', (t) async {
      final repo = FakeSubscriptionRepository(
        offerValue: PaywallOffer.unavailable,
      );
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(subscription: repo),
      );
      await _open(t);
      expect(find.textContaining('CANCEL ANY TIME'), findsNothing);
      expect(find.text(config.ctaLabel), findsOneWidget);
    });

    testWidgets('trial used: the fine print quotes the price only', (t) async {
      final repo = FakeSubscriptionRepository(
        offerValue: SettingsFixtures.offer.copyWith(trialEligible: false),
      );
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(subscription: repo),
      );
      await _open(t);
      expect(find.text('\$79.99 A YEAR · CANCEL ANY TIME'), findsOneWidget);
    });

    testWidgets('positions: eyebrow left, button full width, Not now centred', (
      t,
    ) async {
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await _open(t);
      expect(t.getTopLeft(find.text(config.eyebrow)).dx, lessThan(_width * 0.15));
      expect(
        t.getSize(find.widgetWithText(PrimaryButton, config.ctaLabel)).width,
        greaterThan(_width * 0.85),
      );
      expect(t.getCenter(find.text('Not now')).dx, closeTo(_width / 2, 4));
      expect(t.getCenter(find.text(config.ctaLabel)).dx, closeTo(_width / 2, 4));
    });

    testWidgets('optional item list shows rows; a tappable row closes and runs', (
      t,
    ) async {
      var opened = 0;
      await pumpRouted(
        t,
        _Opener(
          config: config,
          items: [
            UpgradeSheetItem(
              title: 'Primary bath renovation',
              meta: 'IN PROGRESS · PHASE 3 OF 5',
              onTap: () => opened++,
            ),
            const UpgradeSheetItem(
              title: 'Basement finishing',
              meta: 'ON HOLD SINCE AUG 12',
              warn: true,
            ),
          ],
        ),
        overrides: subscriptionOverrides(),
      );
      await _open(t);
      expect(find.text('Primary bath renovation'), findsOneWidget);
      expect(find.text('Basement finishing'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      await t.tap(find.text('Primary bath renovation'));
      await t.pumpAndSettle();
      expect(opened, 1);
      expect(find.text(config.headline), findsNothing);
    });
  });

  group('actions', () {
    testWidgets('the button closes the sheet and opens the paywall', (t) async {
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await _open(t);
      await t.tap(find.text(config.ctaLabel));
      await t.pumpAndSettle();
      expect(find.text('premium route'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('upgrade_dismissed_count_${config.triggerKey}'), isNull);
    });

    testWidgets('Not now closes the sheet and counts a dismissal', (t) async {
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await _open(t);
      await t.tap(find.text('Not now'));
      await t.pumpAndSettle();
      expect(find.text(config.headline), findsNothing);
      expect(find.text('open'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('upgrade_dismissed_count_${config.triggerKey}'), 1);
    });
  });

  group('throttle: 3 dismissals, then quiet for 7 days', () {
    Future<void> openAndExpect(WidgetTester t, {required bool shows}) async {
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.text(config.headline), shows ? findsOneWidget : findsNothing);
    }

    testWidgets('the fourth open is silent', (t) async {
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      for (var i = 0; i < 3; i++) {
        await openAndExpect(t, shows: true);
        await t.tap(find.text('Not now'));
        await t.pumpAndSettle();
      }
      await openAndExpect(t, shows: false);
    });

    testWidgets('three dismissals 8 days ago: it shows again', (t) async {
      final eightDaysAgo = DateTime.now().subtract(const Duration(days: 8));
      SharedPreferences.setMockInitialValues({
        'upgrade_dismissed_count_${config.triggerKey}': 3,
        'upgrade_dismissed_at_${config.triggerKey}':
            eightDaysAgo.millisecondsSinceEpoch,
      });
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await openAndExpect(t, shows: true);
    });

    testWidgets('three dismissals yesterday: still silent', (t) async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      SharedPreferences.setMockInitialValues({
        'upgrade_dismissed_count_${config.triggerKey}': 3,
        'upgrade_dismissed_at_${config.triggerKey}':
            yesterday.millisecondsSinceEpoch,
      });
      await pumpRouted(
        t,
        _Opener(config: config),
        overrides: subscriptionOverrides(),
      );
      await openAndExpect(t, shows: false);
    });
  });

  group('layout', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('sheet with items @ ${viewport.name}, text x$scale', (
          t,
        ) async {
          await pumpScreen(
            t,
            () => _Opener(
              config: config,
              items: const [
                UpgradeSheetItem(
                  title: 'Primary bath renovation',
                  meta: 'IN PROGRESS · PHASE 3 OF 5 · ENDS NOV 6',
                ),
                UpgradeSheetItem(
                  title: 'Basement finishing',
                  meta: 'ON HOLD SINCE AUG 12 · ARCHIVE IT TO FREE A SPOT',
                  warn: true,
                ),
              ],
            ),
            viewport: viewport,
            textScale: scale,
            wrap: scopeWith(subscriptionOverrides()),
          );
          await t.tap(find.text('open'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(find.text('Not now'), findsOneWidget);
        });
      }
    }
  });
}
