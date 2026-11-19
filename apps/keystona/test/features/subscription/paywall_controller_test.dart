import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/services/paywall_controller.dart';

import '../../support/fake_settings_repositories.dart';

void main() {
  late FakeSubscriptionRepository repo;
  late PaywallController controller;

  setUp(() {
    repo = FakeSubscriptionRepository();
    controller = PaywallController(repo);
  });

  test('a purchase succeeds and the repository synced the server', () async {
    final outcome = await controller.buy(PlanChoice.yearly);
    expect(outcome.result, PaywallResult.purchased);
    expect(repo.purchases, [PlanChoice.yearly]);
    expect(repo.syncCalls, 1);
  });

  test('a cancelled store sheet is not an error and syncs nothing', () async {
    repo.purchaseOutcome = PurchaseOutcome.cancelled;
    final outcome = await controller.buy(PlanChoice.monthly);
    expect(outcome.result, PaywallResult.cancelled);
    expect(outcome.message, isNull);
    expect(repo.syncCalls, 0);
  });

  test('no store keys: unavailable, not failed', () async {
    repo.failWith = const SubscriptionUnavailableException();
    expect((await controller.buy(PlanChoice.yearly)).result,
        PaywallResult.unavailable);
    expect((await controller.restore()).result, PaywallResult.unavailable);
  });

  test('a store failure carries the store message', () async {
    repo.failWith = const PurchaseFailedException('Card declined');
    final outcome = await controller.buy(PlanChoice.yearly);
    expect(outcome.result, PaywallResult.failed);
    expect(outcome.message, 'Card declined');
  });

  test('an unexpected error is a failure without a message', () async {
    repo.failWith = StateError('boom');
    final outcome = await controller.buy(PlanChoice.yearly);
    expect(outcome.result, PaywallResult.failed);
    expect(outcome.message, isNull);
  });

  test('restore: found, or nothing to restore', () async {
    expect((await controller.restore()).result, PaywallResult.restored);
    expect(repo.syncCalls, 1);
    repo.restoreResult = false;
    expect((await controller.restore()).result, PaywallResult.nothingToRestore);
  });
}
