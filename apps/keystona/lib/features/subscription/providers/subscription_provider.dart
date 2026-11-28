import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config.dart';
import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';

export '../models/free_limits.dart';

part 'subscription_provider.g.dart';

// Limits and their exceptions live in `models/free_limits.dart`.

// ── Trial status ──────────────────────────────────────────────────────────────

/// Trial state for the current user, derived from the `profiles` table. There
/// is no grace period after a trial (Sprint 7, D4).
class TrialStatus {
  const TrialStatus({
    this.trialEndsAt,
    required this.subscriptionTier,
    this.userId,
  });

  final DateTime? trialEndsAt;
  final String subscriptionTier;

  /// The account these facts were read for. A rebuild keeps the previous
  /// value visible while the next fetch runs, so readers compare this with
  /// the signed-in user and ignore another account's plan.
  final String? userId;

  /// True when the user is on an active trial.
  ///
  /// Deliberately NOT gated on `subscriptionTier == 'premium'`. A signup trial
  /// sits on a row whose tier is still the `'free'` default — nothing writes
  /// that column. Same root cause as the premium gate; see [PremiumAccess].
  bool get isInTrial =>
      trialEndsAt != null && DateTime.now().isBefore(trialEndsAt!);

  /// Days remaining until the trial expires. Returns 0 when not in trial.
  int get daysRemainingInTrial {
    if (trialEndsAt == null) return 0;
    return trialEndsAt!.difference(DateTime.now()).inDays.clamp(0, 30);
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

/// The signed-in user's id, null when signed out or not yet known. Every plan
/// and premium provider watches this so a sign-out or an account switch makes
/// them resolve again for the new user.
@riverpod
String? planUserId(Ref ref) =>
    ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));

/// Reads `subscription_tier` and `trial_ends_at` of one profile row. A
/// provider so tests replace it with a fake; never reaches Supabase there.
typedef ProfilePlanFetcher =
    Future<Map<String, dynamic>?> Function(String userId);

@riverpod
ProfilePlanFetcher profilePlanFetcher(Ref ref) =>
    (userId) => SupabaseService.client
        .from('profiles')
        .select('subscription_tier, trial_ends_at')
        .eq('id', userId)
        .maybeSingle();

/// Streams [CustomerInfo] updates from RevenueCat.
///
/// Immediately fetches the current state, then subscribes to push
/// updates so any purchase or cancellation is reflected in real-time.
@riverpod
Stream<CustomerInfo> customerInfoStream(Ref ref) {
  // Another account has another customer: start over when the user changes.
  ref.watch(planUserIdProvider);
  // No store key yet: never touch the SDK. The stream stays loading, which
  // `PremiumAccess` reads as "unknown" and answers from the server tier.
  if (!AppConfig.revenuecatConfigured) {
    return const Stream<CustomerInfo>.empty();
  }

  final controller = StreamController<CustomerInfo>();

  // Eagerly emit the current state so the first frame is not empty.
  Purchases.getCustomerInfo()
      .then((info) {
        if (!controller.isClosed) controller.add(info);
      })
      .catchError((_) {}); // swallow — listener will catch updates

  void listener(CustomerInfo info) {
    if (!controller.isClosed) controller.add(info);
  }

  Purchases.addCustomerInfoUpdateListener(listener);

  ref.onDispose(() {
    Purchases.removeCustomerInfoUpdateListener(listener);
    controller.close();
  });

  return controller.stream;
}

/// Current active subscription tier label for display purposes.
///
/// Returns `'Pro'` when the `Keystona Pro` entitlement is active,
/// otherwise returns `'Free'`.
@riverpod
String subscriptionTier(Ref ref) {
  final info = ref.watch(customerInfoStreamProvider).value;
  if (info == null) return 'Free';
  if (info.entitlements.active.containsKey('Keystona Pro')) return 'Pro';
  return 'Free';
}

/// Trial and grace-period status for the current user.
///
/// Reads `subscription_tier` and `trial_ends_at` from the `profiles` table.
/// Gracefully returns a free-tier [TrialStatus] when columns are missing or
/// the user is not authenticated.
@riverpod
Future<TrialStatus> trialStatus(Ref ref) async {
  // Watching the user re-runs this on sign-out and on every account switch.
  final userId = ref.watch(planUserIdProvider);
  if (userId == null) return const TrialStatus(subscriptionTier: 'free');
  final fetch = ref.watch(profilePlanFetcherProvider);

  try {
    final row = await fetch(userId);

    if (row == null) {
      return TrialStatus(subscriptionTier: 'free', userId: userId);
    }

    return TrialStatus(
      userId: userId,
      subscriptionTier: row['subscription_tier'] as String? ?? 'free',
      trialEndsAt: row['trial_ends_at'] == null
          ? null
          : DateTime.parse(row['trial_ends_at'] as String),
    );
  } catch (_) {
    // Gracefully degrade when the column doesn't exist yet.
    return TrialStatus(subscriptionTier: 'free', userId: userId);
  }
}
