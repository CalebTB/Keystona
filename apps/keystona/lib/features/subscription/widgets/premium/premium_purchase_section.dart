import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../../models/subscription_state.dart';
import '../../providers/subscription_repository_provider.dart';
import '../../services/paywall_text.dart';
import '../../services/store_label.dart';
import '../../subscription_copy.dart';
import 'premium_notice.dart';
import 'premium_plan_picker.dart';
import 'premium_skeleton.dart';
import 'premium_trial_timeline.dart';

/// Everything below the feature list: plans, timeline, call to action and fine
/// print, or the calm panel that replaces them when there is nothing to buy.
class PremiumPurchaseSection extends ConsumerWidget {
  const PremiumPurchaseSection({
    super.key,
    required this.plan,
    required this.busy,
    required this.onPlanChanged,
    required this.onBuy,
    required this.onClose,
    required this.onSeePlan,
    @visibleForTesting this.storeLabel,
  });

  final PlanChoice plan;
  final bool busy;
  final ValueChanged<PlanChoice> onPlanChanged;
  final VoidCallback onBuy;
  final VoidCallback onClose;
  final VoidCallback onSeePlan;

  /// Overrides the store name in the fine print (tests).
  final String? storeLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscribed =
        ref.watch(
          subscriptionStateProvider.select((s) => s.value?.isPremium),
        ) ??
        false;
    if (subscribed) {
      return PremiumNotice(
        title: SubscriptionCopy.alreadyPremiumTitle,
        body: SubscriptionCopy.alreadyPremiumBody,
        actionLabel: SubscriptionCopy.alreadyPremiumCta,
        onAction: onSeePlan,
      );
    }
    final offer = ref.watch(paywallOfferProvider);
    final data = offer.value;
    if (data == null && offer.hasError) {
      return ErrorView(
        message: SubscriptionCopy.premiumLoadError,
        onRetry: () => ref.invalidate(paywallOfferProvider),
      );
    }
    return AuroraSkeletonSwitcher(
      loading: data == null,
      skeleton: const PremiumSkeleton(),
      child: data == null
          ? const SizedBox.shrink()
          : AuroraRevealItem(
              index: 0,
              child: data.available
                  ? _Plans(
                      offer: data,
                      plan: plan,
                      busy: busy,
                      onPlanChanged: onPlanChanged,
                      onBuy: onBuy,
                      store: storeLabel ?? StoreLabel.current,
                    )
                  : PremiumNotice(
                      title: SubscriptionCopy.notConfiguredTitle,
                      body: SubscriptionCopy.notConfiguredBody,
                      actionLabel: SubscriptionCopy.notConfiguredClose,
                      onAction: onClose,
                    ),
            ),
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans({
    required this.offer,
    required this.plan,
    required this.busy,
    required this.onPlanChanged,
    required this.onBuy,
    required this.store,
  });

  final PaywallOffer offer;
  final PlanChoice plan;
  final bool busy;
  final ValueChanged<PlanChoice> onPlanChanged;
  final VoidCallback onBuy;
  final String store;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.formSection),
      children: [
        PremiumPlanPicker(
          offer: offer,
          selected: plan,
          onChanged: busy ? (_) {} : onPlanChanged,
        ),
        if (offer.trialEligible)
          PremiumTrialTimeline(chargeText: PaywallText.charge(offer, plan)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: a.of(AuroraSpacing.space5),
          children: [
            PrimaryButton(
              label: offer.trialEligible
                  ? SubscriptionCopy.ctaStartTrial
                  : SubscriptionCopy.ctaSubscribe,
              tone: AuroraButtonTone.coral,
              large: true,
              expand: true,
              loading: busy,
              onPressed: busy ? null : onBuy,
            ),
            Text(
              PaywallText.finePrint(offer, plan, store: store),
              textAlign: TextAlign.center,
              style: AuroraSubType.finePrint,
            ),
            const _LegalLinks(),
          ],
        ),
      ],
    );
  }
}

/// Terms and Privacy. No destination exists yet: they are text until the
/// support URLs are decided (listed as a gap).
class _LegalLinks extends StatelessWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context) {
    final link = AuroraSubType.finePrint.copyWith(
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: AuroraSubType.finePrint,
        children: [
          TextSpan(text: SubscriptionCopy.terms, style: link),
          const TextSpan(text: ' · '),
          TextSpan(text: SubscriptionCopy.privacy, style: link),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
