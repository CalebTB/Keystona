import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_subscription.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../services/providers/service_providers.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../settings/models/account_summary.dart';
import '../../settings/models/plan_usage.dart';
import '../../settings/providers/account_repository_provider.dart';
import '../models/premium_access.dart' show kPremiumTiers;
import '../models/subscription_state.dart';
import '../providers/plan_providers.dart';
import '../providers/subscription_provider.dart';
import '../providers/subscription_repository_provider.dart';
import '../services/paywall_controller.dart';
import '../services/paywall_text.dart';
import '../services/plan_details.dart';
import '../subscription_copy.dart';
import '../widgets/plan/plan_back_link.dart';
import '../widgets/plan/plan_skeleton.dart';
import '../widgets/plan/plan_subscription_actions.dart';
import '../widgets/plan/plan_subscription_card.dart';
import '../widgets/plan/plan_usage_card.dart';

/// SettingsPlan (6.4): what the plan includes and how much of it is used
/// (free), or the billing details with manage, switch and cancel (Premium).
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.clock = DateTime.now});

  /// Today, replaced in tests so "days left" is stable.
  final DateTime Function() clock;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  bool _busy = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settings);
    }
  }

  void _openPremium() => context.push(AppRoutes.settingsPremium);

  Future<void> _refresh() async {
    ref.invalidate(subscriptionStateProvider);
    ref.invalidate(accountSummaryProvider);
    ref.invalidate(paywallOfferProvider);
  }

  Future<void> _manage() async {
    if (_busy) return;
    final repository = ref.read(subscriptionRepositoryProvider);
    setState(() => _busy = true);
    try {
      await repository.manage();
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, SubscriptionCopy.planActionFailed);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _switch(PlanDetails details) async {
    final target = details.switchTarget;
    if (target == null || _busy) return;
    final offer = ref.read(paywallOfferProvider).value;
    final price = offer == null || !offer.available
        ? null
        : '${PaywallText.price(offer, target)} '
              '${target == PlanChoice.yearly ? SubscriptionCopy.planPerYear : SubscriptionCopy.planPerMonth}';
    final confirmed = await ConfirmDialog.show(
      context,
      title: SubscriptionCopy.planSwitchTitle,
      message: SubscriptionCopy.planSwitchBody(
        price ?? details.switchLabel ?? '',
      ),
      confirmLabel: SubscriptionCopy.planSwitchConfirm,
      cancelLabel: SubscriptionCopy.planSwitchKeep,
      isDestructive: false,
      onConfirm: () {},
    );
    if (confirmed != true || !mounted) return;
    final controller = ref.read(paywallControllerProvider);
    setState(() => _busy = true);
    final outcome = await controller.buy(target);
    if (!mounted) return;
    setState(() => _busy = false);
    _showSwitchOutcome(outcome);
  }

  void _showSwitchOutcome(PaywallOutcome outcome) {
    switch (outcome.result) {
      case PaywallResult.purchased:
        ref.invalidate(accountSummaryProvider);
      case PaywallResult.cancelled:
        return;
      case PaywallResult.unavailable:
        SnackbarService.showInfo(
          context,
          SubscriptionCopy.storeUnavailable,
          subtitle: SubscriptionCopy.storeUnavailableSub,
        );
      case PaywallResult.failed:
      case PaywallResult.restored:
      case PaywallResult.nothingToRestore:
        SnackbarService.showError(
          context,
          SubscriptionCopy.purchaseFailed,
          subtitle: outcome.message,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final store = ref.watch(subscriptionStateProvider);
    // Same answer as the Settings Plan row: the store, else the account.
    final accountPremium = ref.watch(isPremiumProvider);
    final accountKnown = ref.watch(
      trialStatusProvider.select((t) => t.hasValue || t.hasError),
    );
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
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
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadTop),
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: a.of(AuroraSpacing.space8),
                      children: [
                        PlanBackLink(
                          label: SubscriptionCopy.planBack,
                          onTap: _back,
                        ),
                        const _PlanHeader(),
                        if (store.hasError && store.value == null)
                          ErrorView(
                            message: SubscriptionCopy.planLoadError,
                            onRetry: _refresh,
                          )
                        else
                          AuroraSkeletonSwitcher(
                            loading: store.value == null || !accountKnown,
                            skeleton: const PlanSkeleton(),
                            child: store.value == null || !accountKnown
                                ? const SizedBox.shrink()
                                : !store.value!.isPremium && accountPremium
                                ? const _AccountPremiumBody()
                                : store.value!.isPremium
                                ? _PremiumBody(
                                    state: store.value!,
                                    now: widget.clock(),
                                    busy: _busy,
                                    onManage: _manage,
                                    onSwitch: _switch,
                                  )
                                : AuroraRevealItem(
                                    index: 0,
                                    child: _FreeBody(
                                      onTryPremium: _openPremium,
                                    ),
                                  ),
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
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        Text(SubscriptionCopy.planEyebrow, style: AuroraType.label),
        Text(SubscriptionCopy.planTitle, style: AuroraSubType.screenTitle),
      ],
    );
  }
}

/// Free: the usage card, the call to action and the limit line.
class _FreeBody extends ConsumerWidget {
  const _FreeBody({required this.onTryPremium});

  final VoidCallback onTryPremium;

  static String? _atLimitNoun(AccountSummary s) {
    if (PlanUsage.projects(s).isAtLimit) return SubscriptionCopy.nounProject;
    if (PlanUsage.documents(s).isAtLimit) return SubscriptionCopy.nounDocument;
    if (PlanUsage.contacts(s).isAtLimit) return SubscriptionCopy.nounContact;
    return null;
  }

  static const List<String> _names = [
    SubscriptionCopy.usageDocuments,
    SubscriptionCopy.usageProjects,
    SubscriptionCopy.usageContacts,
    SubscriptionCopy.usageScans,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(accountSummaryProvider);
    final data = summary.value;
    if (data == null && summary.hasError) {
      return ErrorView(
        message: SubscriptionCopy.planLoadError,
        onRetry: () => ref.invalidate(accountSummaryProvider),
      );
    }
    return AuroraSkeletonSwitcher(
      loading: data == null,
      skeleton: const PlanSkeleton(),
      child: data == null ? const SizedBox.shrink() : _freeContent(ref, data),
    );
  }

  Widget _freeContent(WidgetRef ref, AccountSummary data) {
    final a = ref.context.aurora;
    final since = ref.watch(memberSinceProvider);
    final offer = ref.watch(paywallOfferProvider).value;
    final trial = offer != null && offer.available && offer.trialEligible;
    final noun = _atLimitNoun(data);
    final usage = PlanUsage.forPlan(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space8),
      children: [
        AuroraRevealItem(
          index: 0,
          child: PlanUsageCard(
            since: since == null
                ? null
                : SubscriptionCopy.planSince(
                    DateFormat.yMMM().format(since).toUpperCase(),
                  ),
            usage: [
              for (var i = 0; i < usage.length; i++)
                (name: _names[i], usage: usage[i]),
            ],
          ),
        ),
        AuroraRevealItem(
          index: 1,
          child: PrimaryButton(
            label: trial
                ? SubscriptionCopy.planTryPremium
                : SubscriptionCopy.planSeePremium,
            tone: AuroraButtonTone.coral,
            expand: true,
            onPressed: onTryPremium,
          ),
        ),
        if (noun != null)
          AuroraRevealItem(
            index: 2,
            child: Text(
              SubscriptionCopy.planAtLimit(noun),
              textAlign: TextAlign.center,
              style: AuroraSubType.caption,
            ),
          ),
      ],
    );
  }
}

/// Premium granted by the account with no store subscription: the card with
/// what is known and the reassurance line, no billing rows or store actions.
class _AccountPremiumBody extends ConsumerWidget {
  const _AccountPremiumBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final trial = ref.watch(trialStatusProvider).value;
    final details = PlanDetails.account(
      trialDaysLeft:
          trial != null &&
              trial.isInTrial &&
              !kPremiumTiers.contains(trial.subscriptionTier)
          ? trial.daysRemainingInTrial
          : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space8),
      children: [
        AuroraRevealItem(
          index: 0,
          child: PlanSubscriptionCard(details: details),
        ),
        AuroraRevealItem(
          index: 1,
          child: Text(details.footer, style: AuroraType.helper),
        ),
      ],
    );
  }
}

/// Premium or trial: billing details and the store actions.
class _PremiumBody extends ConsumerWidget {
  const _PremiumBody({
    required this.state,
    required this.now,
    required this.busy,
    required this.onManage,
    required this.onSwitch,
  });

  final SubscriptionState state;
  final DateTime now;
  final bool busy;
  final VoidCallback onManage;
  final void Function(PlanDetails) onSwitch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final offer =
        ref.watch(paywallOfferProvider).value ?? PaywallOffer.unavailable;
    final details = PlanDetails.from(state, offer, now: now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space8),
      children: [
        AuroraRevealItem(
          index: 0,
          child: PlanSubscriptionCard(details: details),
        ),
        AuroraRevealItem(
          index: 1,
          child: PlanSubscriptionActions(
            details: details,
            onManage: busy ? null : onManage,
            onSwitch: busy ? null : () => onSwitch(details),
            onCancel: busy ? null : onManage,
          ),
        ),
      ],
    );
  }
}
