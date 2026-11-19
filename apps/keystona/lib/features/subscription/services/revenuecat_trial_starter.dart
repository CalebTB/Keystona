import '../../onboarding/models/onboarding_models.dart';
import '../../onboarding/services/onboarding_services.dart';
import '../models/subscription_state.dart';
import '../repositories/subscription_repository.dart';

/// Starts the onboarding trial through the store: the same purchase the
/// paywall makes. Throws when the store is unavailable (the trial screen shows
/// its retry message and keeps "Not now").
class RevenueCatTrialStarter implements TrialStarter {
  const RevenueCatTrialStarter(this._repository);

  final SubscriptionRepository _repository;

  @override
  Future<bool> startTrial(OnbPlan plan) async {
    final outcome = await _repository.purchase(
      plan == OnbPlan.yearly ? PlanChoice.yearly : PlanChoice.monthly,
    );
    return outcome == PurchaseOutcome.purchased;
  }
}
