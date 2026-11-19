import '../models/subscription_state.dart';
import '../repositories/subscription_repository.dart';

/// What a purchase or restore attempt came to.
enum PaywallResult {
  purchased,

  /// The user closed the store sheet: not an error, nothing to show.
  cancelled,

  /// No store keys, no offering or no network: a calm message.
  unavailable,
  failed,
  restored,
  nothingToRestore,
}

class PaywallOutcome {
  const PaywallOutcome(this.result, {this.message});

  final PaywallResult result;

  /// The store's own explanation of a failure (never PII).
  final String? message;
}

/// Buy and restore with every failure mapped to a [PaywallResult]. The
/// repository calls `syncServer()` itself after a purchase or restore.
class PaywallController {
  const PaywallController(this._repository);

  final SubscriptionRepository _repository;

  Future<PaywallOutcome> buy(PlanChoice plan) async {
    try {
      final outcome = await _repository.purchase(plan);
      return PaywallOutcome(
        outcome == PurchaseOutcome.cancelled
            ? PaywallResult.cancelled
            : PaywallResult.purchased,
      );
    } on SubscriptionUnavailableException {
      return const PaywallOutcome(PaywallResult.unavailable);
    } on PurchaseFailedException catch (e) {
      return PaywallOutcome(PaywallResult.failed, message: e.message);
    } catch (_) {
      return const PaywallOutcome(PaywallResult.failed);
    }
  }

  Future<PaywallOutcome> restore() async {
    try {
      final active = await _repository.restore();
      return PaywallOutcome(
        active ? PaywallResult.restored : PaywallResult.nothingToRestore,
      );
    } on SubscriptionUnavailableException {
      return const PaywallOutcome(PaywallResult.unavailable);
    } on PurchaseFailedException catch (e) {
      return PaywallOutcome(PaywallResult.failed, message: e.message);
    } catch (_) {
      return const PaywallOutcome(PaywallResult.failed);
    }
  }
}
