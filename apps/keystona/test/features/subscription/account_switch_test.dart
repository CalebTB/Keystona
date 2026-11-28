import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/auth/providers/auth_provider.dart';
import 'package:keystona/features/subscription/providers/subscription_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AuthState _signedIn(String id) => AuthState(
  AuthChangeEvent.signedIn,
  Session(
    accessToken: 'token-$id',
    tokenType: 'bearer',
    user: User(
      id: id,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
  ),
);

const _signedOut = AuthState(AuthChangeEvent.signedOut, null);

/// Audit 42: after logging out of a Premium account and into a free one, the
/// Settings Plan row and the Docs header still said Premium until a cold
/// start. `trialStatus` read `auth.currentUser` once and never again.
void main() {
  test('plan and premium providers follow the signed-in user', () async {
    final auth = StreamController<AuthState>();
    final free = Completer<Map<String, dynamic>?>();
    final rows = <String, Future<Map<String, dynamic>?> Function()>{
      'premium-user': () async => {
        'subscription_tier': 'premium',
        'trial_ends_at': null,
      },
      'free-user': () => free.future,
    };
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateProvider.overrideWith((ref) => auth.stream),
        profilePlanFetcherProvider.overrideWithValue((id) => rows[id]!()),
        customerInfoStreamProvider.overrideWith((ref) {
          ref.watch(planUserIdProvider);
          return const Stream.empty();
        }),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await auth.close();
    });
    // The app keeps these alive for the whole session.
    container.listen(isPremiumProvider, (_, _) {});
    container.listen(trialStatusProvider, (_, _) {});
    container.listen(subscriptionTierProvider, (_, _) {});

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    auth.add(_signedIn('premium-user'));
    await settle();
    await container.read(trialStatusProvider.future);
    expect(container.read(isPremiumProvider), isTrue);

    auth.add(_signedOut);
    await settle();
    expect(container.read(isPremiumProvider), isFalse);
    expect(container.read(subscriptionTierProvider), 'Free');

    // The free account: until its profile row arrives, the previous
    // account's Premium must not show.
    auth.add(_signedIn('free-user'));
    await settle();
    expect(container.read(isPremiumProvider), isFalse);

    free.complete({'subscription_tier': 'free', 'trial_ends_at': null});
    await container.read(trialStatusProvider.future);
    expect(container.read(isPremiumProvider), isFalse);
    expect(container.read(trialStatusProvider).value?.subscriptionTier, 'free');
    expect(container.read(subscriptionTierProvider), 'Free');
  });

  // No signed-out event in between: the rebuild still shows the Premium
  // account's facts while the free account's row loads, and isPremium must
  // ignore them because they belong to another user.
  test('a direct switch never shows the previous account as premium', () async {
    final auth = StreamController<AuthState>();
    final free = Completer<Map<String, dynamic>?>();
    final rows = <String, Future<Map<String, dynamic>?> Function()>{
      'premium-user': () async => {
        'subscription_tier': 'premium',
        'trial_ends_at': null,
      },
      'free-user': () => free.future,
    };
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateProvider.overrideWith((ref) => auth.stream),
        profilePlanFetcherProvider.overrideWithValue((id) => rows[id]!()),
        customerInfoStreamProvider.overrideWith((ref) {
          ref.watch(planUserIdProvider);
          return const Stream.empty();
        }),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await auth.close();
    });
    container.listen(isPremiumProvider, (_, _) {});
    container.listen(trialStatusProvider, (_, _) {});

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    auth.add(_signedIn('premium-user'));
    await settle();
    await container.read(trialStatusProvider.future);
    expect(container.read(isPremiumProvider), isTrue);

    auth.add(_signedIn('free-user'));
    await settle();
    expect(container.read(trialStatusProvider).value?.userId, 'premium-user');
    expect(container.read(isPremiumProvider), isFalse);

    free.complete({'subscription_tier': 'free', 'trial_ends_at': null});
    await container.read(trialStatusProvider.future);
    expect(container.read(isPremiumProvider), isFalse);
  });
}
