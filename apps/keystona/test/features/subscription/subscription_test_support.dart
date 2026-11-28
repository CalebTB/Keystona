import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/subscription/models/premium_access.dart';
import 'package:keystona/features/subscription/providers/subscription_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:keystona/features/subscription/providers/plan_providers.dart';
import 'package:keystona/features/subscription/providers/subscription_repository_provider.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';

/// Overrides every store and account dependency of the Plan and Premium
/// screens with fakes. Nothing reaches RevenueCat or Supabase.
List<Override> subscriptionOverrides({
  FakeSubscriptionRepository? subscription,
  FakeAccountRepository? account,

  /// What the account itself says (server tier or profile trial), apart from
  /// the store. Free unless a test says otherwise.
  TrialStatus trial = const TrialStatus(subscriptionTier: 'free'),
}) => [
  trialStatusProvider.overrideWith((ref) async => trial),
  isPremiumProvider.overrideWith(
    (ref) => PremiumAccess.resolve(
      activeEntitlementIds: null,
      serverTier: trial.subscriptionTier,
      trialEndsAt: trial.trialEndsAt,
      now: DateTime.now(),
    ).isPremium,
  ),
  subscriptionRepositoryProvider.overrideWithValue(
    subscription ?? FakeSubscriptionRepository(),
  ),
  accountRepositoryProvider.overrideWithValue(
    account ?? FakeAccountRepository(),
  ),
  memberSinceProvider.overrideWithValue(DateTime(2026, 6, 12)),
];

/// Wraps a screen for [testResponsive] / [pumpScreen].
Widget Function(Widget) scopeWith(List<Override> overrides) =>
    (app) =>
        ProviderScope(overrides: overrides, retry: (_, _) => null, child: app);

/// Pumps [screen] at [viewport] and waits for its data.
Future<void> pumpScoped(
  WidgetTester tester,
  Widget screen, {
  required List<Override> overrides,
  TestViewport viewport = const TestViewport('phone 390x844', Size(390, 844)),
  double textScale = 1.0,
}) async {
  await pumpScreen(
    tester,
    () => screen,
    viewport: viewport,
    textScale: textScale,
    wrap: scopeWith(overrides),
  );
  await tester.pumpAndSettle();
}

/// Pumps [screen] at `/screen` inside a router that also has the routes it
/// navigates to, each drawn as a marker text.
Future<GoRouter> pumpRouted(
  WidgetTester tester,
  Widget screen, {
  required List<Override> overrides,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  GoRoute marker(String path, String text) => GoRoute(
    path: path,
    builder: (_, _) => Scaffold(body: Text(text)),
  );
  final router = GoRouter(
    initialLocation: '/screen',
    routes: [
      GoRoute(path: '/screen', builder: (_, _) => screen),
      marker(AppRoutes.settings, 'settings route'),
      marker(AppRoutes.settingsPremium, 'premium route'),
      marker(AppRoutes.settingsPlan, 'plan route'),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: (_, _) => null,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// The summary and store fixtures most tests start from.
abstract final class SubFixtures {
  static FakeSubscriptionRepository storeFree() => FakeSubscriptionRepository();

  static FakeSubscriptionRepository storeTrial() =>
      FakeSubscriptionRepository(state: SettingsFixtures.storeTrialDay4);
}
