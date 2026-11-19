import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/premium_access.dart';
import '../models/subscription_state.dart';
import 'subscription_repository.dart';

/// RevenueCat implementation. Every method degrades when [configured] is
/// false (no store keys yet): nothing calls the SDK.
class RevenueCatSubscriptionRepository implements SubscriptionRepository {
  RevenueCatSubscriptionRepository(
    this._client, {
    required bool Function() configured,
  }) : _configured = configured;

  final SupabaseClient _client;
  final bool Function() _configured;

  @override
  Stream<SubscriptionState> watch() {
    if (!_configured()) return Stream.value(SubscriptionState.free);
    late final StreamController<SubscriptionState> controller;
    void listener(CustomerInfo info) {
      if (!controller.isClosed) controller.add(stateFrom(info));
    }

    controller = StreamController<SubscriptionState>(
      onListen: () {
        Purchases.getCustomerInfo()
            .then(listener)
            .catchError((Object _) => controller.add(SubscriptionState.free));
        Purchases.addCustomerInfoUpdateListener(listener);
      },
      onCancel: () {
        Purchases.removeCustomerInfoUpdateListener(listener);
        controller.close();
      },
    );
    return controller.stream;
  }

  /// Maps the SDK's customer info to our state.
  static SubscriptionState stateFrom(CustomerInfo info) {
    final entitlement = info.entitlements.active[kProEntitlementId];
    if (entitlement == null) return SubscriptionState.free;
    final id = entitlement.productIdentifier.toLowerCase();
    return SubscriptionState(
      isPremium: true,
      isTrial: entitlement.periodType == PeriodType.trial,
      expiresAt: entitlement.expirationDate == null
          ? null
          : DateTime.tryParse(entitlement.expirationDate!),
      willRenew: entitlement.willRenew,
      plan: id.contains('annual') || id.contains('year')
          ? PlanChoice.yearly
          : id.contains('month')
          ? PlanChoice.monthly
          : null,
      store: switch (entitlement.store) {
        Store.appStore || Store.macAppStore => BillingStore.appStore,
        Store.playStore => BillingStore.playStore,
        _ => BillingStore.other,
      },
      managementUrl: info.managementURL,
    );
  }

  Future<Package?> _package(PlanChoice plan) async {
    final offerings = await Purchases.getOfferings();
    final current = offerings.current;
    if (current == null) return null;
    return plan == PlanChoice.yearly ? current.annual : current.monthly;
  }

  @override
  Future<PaywallOffer> offer() async {
    if (!_configured()) return PaywallOffer.unavailable;
    try {
      final yearly = await _package(PlanChoice.yearly);
      final monthly = await _package(PlanChoice.monthly);
      if (yearly == null || monthly == null) return PaywallOffer.unavailable;
      return PaywallOffer(
        available: true,
        currencyCode: yearly.storeProduct.currencyCode,
        yearlyAmount: yearly.storeProduct.price,
        monthlyAmount: monthly.storeProduct.price,
        yearlyPriceString: yearly.storeProduct.priceString,
        monthlyPriceString: monthly.storeProduct.priceString,
        trialEligible: await trialEligible(),
      );
    } catch (_) {
      return PaywallOffer.unavailable;
    }
  }

  @override
  Future<PurchaseOutcome> purchase(PlanChoice plan) async {
    if (!_configured()) throw const SubscriptionUnavailableException();
    try {
      final package = await _package(plan);
      if (package == null) throw const SubscriptionUnavailableException();
      await Purchases.purchase(PurchaseParams.package(package));
      await syncServer();
      return PurchaseOutcome.purchased;
    } on PurchasesError catch (e) {
      if (e.code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      throw PurchaseFailedException(e.message);
    } on PlatformException catch (e) {
      final cancelled =
          PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError;
      if (cancelled) return PurchaseOutcome.cancelled;
      throw PurchaseFailedException(e.message ?? 'Purchase failed');
    }
  }

  @override
  Future<bool> restore() async {
    if (!_configured()) throw const SubscriptionUnavailableException();
    try {
      final info = await Purchases.restorePurchases();
      final active = info.entitlements.active.containsKey(kProEntitlementId);
      if (active) await syncServer();
      return active;
    } on PlatformException catch (e) {
      throw PurchaseFailedException(e.message ?? 'Restore failed');
    }
  }

  @override
  Future<void> manage() async {
    if (!_configured()) throw const SubscriptionUnavailableException();
    final info = await Purchases.getCustomerInfo();
    final url = info.managementURL;
    if (url == null) throw const SubscriptionUnavailableException();
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) throw const SubscriptionUnavailableException();
  }

  @override
  Future<bool> syncServer() async {
    final session = _client.auth.currentSession;
    if (session == null) return false;
    try {
      await _client.functions.invoke(
        'sync-subscription',
        headers: {'Authorization': 'Bearer ${session.accessToken}'},
      );
      return true;
    } on FunctionException {
      // 503 revenuecat_not_configured, or any server error: skip quietly.
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> trialEligible() async {
    if (!_configured()) return false;
    try {
      final yearly = await _package(PlanChoice.yearly);
      if (yearly == null) return false;
      final result = await Purchases.checkTrialOrIntroductoryPriceEligibility([
        yearly.storeProduct.identifier,
      ]);
      final status = result[yearly.storeProduct.identifier]?.status;
      if (status == IntroEligibilityStatus.introEligibilityStatusIneligible) {
        return false;
      }
      // Unknown (Android, missing group info): offer the trial only when the
      // product carries one.
      if (status == IntroEligibilityStatus.introEligibilityStatusUnknown) {
        return yearly.storeProduct.introductoryPrice != null;
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
