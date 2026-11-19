import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/auth_provider.dart';
import '../services/paywall_controller.dart';
import 'subscription_repository_provider.dart';

part 'plan_providers.g.dart';

/// When the signed-in user's account was created ("SINCE JUN 2026"); null
/// when unknown.
@riverpod
DateTime? memberSince(Ref ref) {
  final raw = ref.watch(
    authStateProvider.select((s) => s.value?.session?.user.createdAt),
  );
  return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
}

/// Buy and restore, with every failure mapped to a result.
@riverpod
PaywallController paywallController(Ref ref) =>
    PaywallController(ref.watch(subscriptionRepositoryProvider));
