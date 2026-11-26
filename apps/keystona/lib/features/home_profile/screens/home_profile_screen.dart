import '../../../core/motion/routes/card_origin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/error_view.dart';
import '../../maintenance/providers/home_health_score_provider.dart';
import '../../maintenance/providers/reminders_providers.dart';
import '../home_profile_copy.dart';
import '../models/home_profile_overview.dart';
import '../models/item_ref.dart';
import '../providers/home_profile_provider.dart';
import '../widgets/home_common/home_page_frame.dart';
import '../widgets/home_profile/history_report_card.dart';
import '../widgets/home_profile/profile_actions.dart';
import '../widgets/home_profile/profile_content.dart';
import '../widgets/home_profile/profile_skeleton.dart';
import '../widgets/home_profile/profile_top_bar.dart';
import '../../../services/providers/service_providers.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';

/// Home profile (kit: HomeProfile): the cover photo, the address and facts, a
/// callout for the item most worn out, the upkeep score, the systems, the next
/// five years of replacements and the property details. Route:
/// `/home/profile`.
///
/// Ends with the Home History Report card (Premium opens the builder, free
/// users the paywall).
///
/// Left out for want of a data source: the Records and Emergency scores, the
/// "up N since Sep" trend, the project card and "Recently".
class HomeProfileScreen extends ConsumerWidget {
  const HomeProfileScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  ProfileActions _actions(BuildContext context) => ProfileActions(
    onEdit: () => context.push(AppRoutes.homeEdit),
    onOpenSystem: (ItemRef item) => context.push(
      AppRoutes.homeSystemDetail.replaceFirst(':systemId', item.id),
      extra: CardOrigin.fromLastTap(context),
    ),
    onAllSystems: () => context.push(AppRoutes.homeSystems),
    onAppliances: () => context.push(AppRoutes.homeAppliances),
    onScan: () => context.push(AppRoutes.homeScan),
    onAround: () => context.push(AppRoutes.homeReminders),
    onLifespan: () => context.push(AppRoutes.homeLifespan),
    onTasks: () => context.go(AppRoutes.maintenance),
  );

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(homeProfileProvider);
    await ref.read(homeProfileProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      CardOriginProbe(child: _body(context, ref));

  Widget _body(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(homeProfileProvider);
    if (overview.hasError) {
      final error = overview.error;
      return _Message(
        onBack: () => _back(context),
        child: error is NoPropertyException
            ? EmptyState(
                icon: Icons.home_outlined,
                title: HomeProfileCopy.noHomeTitle,
                subtitle: HomeProfileCopy.noHomeBody,
                actionLabel: HomeProfileCopy.noHomeAction,
                onAction: () => context.push(AppRoutes.onboardingProperty),
                accent: true,
              )
            : ErrorView(
                message: HomeProfileCopy.loadError,
                onRetry: () => ref.invalidate(homeProfileProvider),
              ),
      );
    }
    return _Loaded(
      overview: overview.value,
      actions: _actions(context),
      onBack: () => _back(context),
      onRefresh: () => _refresh(ref),
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.overview,
    required this.actions,
    required this.onBack,
    required this.onRefresh,
  });

  /// Null while the first load runs: the skeleton shows.
  final HomeProfileOverview? overview;
  final ProfileActions actions;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final data = overview;
    return HomePageFrame(
      onRefresh: onRefresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileTopBar(
            backLabel: HomeProfileCopy.back,
            onBack: onBack,
            editLabel: data == null ? null : HomeProfileCopy.edit,
            onEdit: data == null ? null : actions.onEdit,
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          AuroraSkeletonSwitcher(
            loading: data == null,
            skeleton: const ProfileSkeleton(),
            child: data == null
                ? const SizedBox.shrink()
                : _Body(overview: data, actions: actions),
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.overview, required this.actions});

  final HomeProfileOverview overview;
  final ProfileActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final health = ref.watch(homeHealthScoreProvider.select((v) => v.value));
    final aroundMeta = ref.watch(
      remindersProvider.select((v) {
        final items = v.value?.items;
        if (items == null) return null;
        final around = items.where((i) => i.isAroundTheHouse).toList();
        return HomeProfileCopy.aroundMeta(
          around.length,
          around.where((i) => !i.enabled).length,
        );
      }),
    );
    final premium = ref.watch(isPremiumProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileContent(
          overview: overview,
          actions: actions,
          health: health,
          aroundMeta: aroundMeta,
          premium: premium,
        ),
        SizedBox(height: a.of(AuroraSpacing.space9)),
        AuroraRevealItem(
          index: 7,
          child: HistoryReportCard(
            propertyId: overview.property.id,
            onTap: () => context.push(
              premium ? AppRoutes.reportBuilder : AppRoutes.settingsPremium,
            ),
          ),
        ),
      ],
    );
  }
}

/// A back bar over a centered message (empty or error).
class _Message extends StatelessWidget {
  const _Message({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HomePageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileTopBar(backLabel: HomeProfileCopy.back, onBack: onBack),
          child,
        ],
      ),
    );
  }
}
