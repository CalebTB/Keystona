import 'package:keystona/core/providers/provider_retry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:keystona/features/auth/providers/auth_provider.dart';
import 'package:keystona/features/settings/models/account_summary.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/settings/providers/settings_identity_provider.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/providers/subscription_repository_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import 'fake_settings_repositories.dart';
import 'settings_fixtures.dart';

/// Overrides for the Hub, Profile and Help screens: fake repositories, a
/// fixed identity and address, no store, no platform calls.
class SettingsHarness {
  SettingsHarness({
    AccountSummary? summary,
    SubscriptionState store = SubscriptionState.free,
    this.premium = false,
    this.usesPassword = true,
    this.address = '1428 Elm Hollow Ln',
    this.homeLoading = false,
    FakeAccountRepository? account,
  }) : account = account ?? FakeAccountRepository(summary),
       subscription = FakeSubscriptionRepository(state: store);

  final FakeAccountRepository account;
  final FakeSubscriptionRepository subscription;
  final bool premium;
  final bool usesPassword;
  final String? address;

  /// The home has not loaded yet (the Home row shows a placeholder).
  final bool homeLoading;
  int mailOpened = 0;

  List<Override> get overrides => [
    accountRepositoryProvider.overrideWithValue(account),
    subscriptionRepositoryProvider.overrideWithValue(subscription),
    isPremiumProvider.overrideWithValue(premium),
    profileIdentityProvider.overrideWithValue(
      ProfileIdentity(
        name: 'Caleb',
        email: 'caleb@email.com',
        usesPassword: usesPassword,
      ),
    ),
    hubAddressProvider.overrideWithValue(address),
    hubHomeLoadingProvider.overrideWithValue(homeLoading),
    appVersionProvider.overrideWith((ref) async => '1.0 (42)'),
    mailAppLauncherProvider.overrideWithValue(() async {
      mailOpened++;
      return true;
    }),
  ];

  Widget wrap(Widget app) =>
      ProviderScope(retry: noAutomaticRetry, overrides: overrides, child: app);

  static AccountSummary get free => SettingsFixtures.free;
}
