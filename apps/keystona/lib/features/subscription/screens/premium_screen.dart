import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_subscription.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../onboarding/widgets/onb_grid_backdrop.dart';
import '../../settings/providers/account_repository_provider.dart';
import '../models/subscription_state.dart';
import '../providers/plan_providers.dart';
import '../providers/subscription_provider.dart';
import '../providers/subscription_repository_provider.dart';
import '../services/paywall_controller.dart';
import '../subscription_copy.dart';
import '../widgets/premium/premium_close_bar.dart';
import '../widgets/premium/premium_feature_list.dart';
import '../widgets/premium/premium_header.dart';
import '../widgets/premium/premium_purchase_section.dart';
import '../widgets/premium/premium_unlocked_view.dart';

/// SettingsPremium (6.5): the paywall. A full-screen modal with a close
/// button at the left and Restore at the right.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  PlanChoice _plan = PlanChoice.yearly;
  bool _busy = false;

  /// Set when the server-confirmed state flips from free to Premium while
  /// this screen is open (S10): the unlock plays once and stays up.
  bool _unlocked = false;

  /// The account was seen as free while this screen was open.
  bool _sawFree = false;

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settings);
    }
  }

  void _seePlan() => context.pushReplacement(AppRoutes.settingsPlan);

  Future<void> _buy() => _run((c) => c.buy(_plan));

  Future<void> _restore() => _run((c) => c.restore());

  Future<void> _run(
    Future<PaywallOutcome> Function(PaywallController) act,
  ) async {
    if (_busy) return;
    final controller = ref.read(paywallControllerProvider);
    setState(() => _busy = true);
    final outcome = await act(controller);
    if (!mounted) return;
    setState(() => _busy = false);
    _show(outcome);
  }

  void _show(PaywallOutcome outcome) {
    switch (outcome.result) {
      case PaywallResult.cancelled:
        return; // The user closed the store sheet: not an error.
      case PaywallResult.purchased:
      case PaywallResult.restored:
        ref.invalidate(accountSummaryProvider);
        ref.invalidate(customerInfoStreamProvider);
        // The store said yes, the server has not necessarily. This screen saw
        // the account as free, so wait: the unlock plays when the server
        // state flips (`_onState`), never on this callback.
        if (_unlocked || _sawFree) return;
        // Already Premium when the screen opened (a restore): nothing to play.
        final bought = outcome.result == PaywallResult.purchased;
        SnackbarService.showSuccess(
          context,
          bought ? SubscriptionCopy.welcome : SubscriptionCopy.restored,
        );
        _close();
      case PaywallResult.nothingToRestore:
        SnackbarService.showInfo(
          context,
          SubscriptionCopy.nothingToRestore,
          subtitle: SubscriptionCopy.nothingToRestoreSub,
        );
      case PaywallResult.unavailable:
        SnackbarService.showInfo(
          context,
          SubscriptionCopy.storeUnavailable,
          subtitle: SubscriptionCopy.storeUnavailableSub,
        );
      case PaywallResult.failed:
        SnackbarService.showError(
          context,
          SubscriptionCopy.purchaseFailed,
          subtitle: outcome.message,
        );
    }
  }

  void _onState(
    AsyncValue<SubscriptionState>? before,
    AsyncValue<SubscriptionState> now,
  ) {
    // Only a real flip counts: the previous value must be known and free.
    // An account that opens already Premium (previous loading) never plays.
    if (now.value?.isPremium == false) _sawFree = true;
    final wasFree = before?.value?.isPremium == false;
    if (wasFree && now.value?.isPremium == true && !_unlocked) {
      setState(() => _unlocked = true);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(paywallOfferProvider);
    await ref.read(paywallOfferProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    ref.listen(subscriptionStateProvider, _onState);
    final state = ref.watch(subscriptionStateProvider).value;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: OnbGridBackdrop()),
          SafeArea(
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                AuroraArchRefresh(onRefresh: _refresh),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          a.of(AuroraSpacing.space8),
                          a.of(AuroraSpacing.screenPadTop),
                          a.of(AuroraSpacing.space8),
                          a.of(AuroraSpacing.space9),
                        ),
                        child: _unlocked
                            ? PremiumUnlockedView(
                                expiresAt: state?.expiresAt,
                                willRenew: state?.willRenew ?? true,
                                onManage: () => ref
                                    .read(subscriptionRepositoryProvider)
                                    .manage(),
                                onClose: _close,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: a.of(AuroraSubSizes.paywallGap),
                                children: [
                                  PremiumCloseBar(
                                    onClose: _close,
                                    onRestore: _busy ? null : _restore,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: a.of(
                                        AuroraSubSizes.paywallHeaderTop,
                                      ),
                                    ),
                                    child: const PremiumHeader(),
                                  ),
                                  const PremiumFeatureList(),
                                  PremiumPurchaseSection(
                                    plan: _plan,
                                    busy: _busy,
                                    onPlanChanged: (p) =>
                                        setState(() => _plan = p),
                                    onBuy: _buy,
                                    onClose: _close,
                                    onSeePlan: _seePlan,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
