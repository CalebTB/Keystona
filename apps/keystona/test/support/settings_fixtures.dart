import 'package:keystona/features/settings/models/account_summary.dart';
import 'package:keystona/features/subscription/models/free_limits.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';

/// Settings and Premium states with the numbers the kit draws
/// (design/screens/s07-settings-premium). "Today" is Oct 5, 2026.
abstract final class SettingsFixtures {
  static final DateTime today = DateTime(2026, 10, 5, 12);

  /// Free plan, mid-use: 12 documents, 2 of 2 projects, 8 of 10 contacts.
  static const AccountSummary free = AccountSummary(
    documentsCount: 12,
    documentsBytes: 340 * 1024 * 1024,
    projectsCount: 2,
    projectsActualSpent: 27000,
    emergencyContactsCount: 8,
    pinnedContactsCount: 2,
    remindersOffCount: 5,
    taskCompletionsCount: 34,
    systemsCount: 9,
    appliancesCount: 4,
    yearBuilt: 1998,
  );

  /// Everything at its free cap.
  static final AccountSummary atLimit = free.copyWith(
    documentsCount: FreeLimits.documents,
    projectsCount: FreeLimits.projects,
    emergencyContactsCount: FreeLimits.contacts,
    pinnedContactsCount: FreeLimits.pins,
  );

  /// Trial day 4: 26 days left.
  static final AccountSummary trialDay4 = free.copyWith(
    subscriptionTier: 'premium',
    subscriptionPeriod: 'trial',
    trialEndsAt: today.add(const Duration(days: 26)),
    subscriptionExpiresAt: today.add(const Duration(days: 26)),
  );

  static final AccountSummary premiumYearly = free.copyWith(
    subscriptionTier: 'premium',
    subscriptionPeriod: 'normal',
    subscriptionExpiresAt: DateTime(2027, 11, 4),
  );

  static final AccountSummary pendingDeletion = free.copyWith(
    accountStatus: 'pending_deletion',
    deletionScheduledAt: DateTime(2026, 11, 4),
  );

  // Store-side state.
  static const SubscriptionState storeFree = SubscriptionState.free;

  static final SubscriptionState storeTrialDay4 = SubscriptionState(
    isPremium: true,
    isTrial: true,
    expiresAt: today.add(const Duration(days: 26)),
    plan: PlanChoice.yearly,
    store: BillingStore.appStore,
  );

  static final SubscriptionState storePremiumYearly = SubscriptionState(
    isPremium: true,
    expiresAt: DateTime(2027, 11, 4),
    plan: PlanChoice.yearly,
    store: BillingStore.appStore,
  );

  /// $79.99 a year, $9.99 a month, trial available.
  static const PaywallOffer offer = PaywallOffer(
    available: true,
    yearlyAmount: 79.99,
    monthlyAmount: 9.99,
    yearlyPriceString: r'$79.99',
    monthlyPriceString: r'$9.99',
  );
}
