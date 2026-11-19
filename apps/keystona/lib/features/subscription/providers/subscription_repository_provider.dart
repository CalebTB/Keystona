import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config.dart';
import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/subscription_state.dart';
import '../repositories/revenuecat_subscription_repository.dart';
import '../repositories/subscription_repository.dart';

part 'subscription_repository_provider.g.dart';

/// Store access behind the Plan and Premium screens. Tests override it with
/// `FakeSubscriptionRepository`. Rebuilt when the signed-in user changes.
@riverpod
SubscriptionRepository subscriptionRepository(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return RevenueCatSubscriptionRepository(
    SupabaseService.client,
    configured: () => AppConfig.revenuecatConfigured,
  );
}

/// The live subscription state (Free until the store answers).
@riverpod
Stream<SubscriptionState> subscriptionState(Ref ref) =>
    ref.watch(subscriptionRepositoryProvider).watch();

/// Prices and trial eligibility for the paywall.
@riverpod
Future<PaywallOffer> paywallOffer(Ref ref) =>
    ref.watch(subscriptionRepositoryProvider).offer();
