import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../home_copy.dart';
import '../../models/home_snapshot.dart';
import '../../providers/home_session_provider.dart';
import '../../services/home_format.dart';
import '../../services/home_score_service.dart';
import '../shared/home_banner_card.dart';
import '../shared/home_hero.dart';
import '../shared/home_quick_actions.dart';
import '../shared/this_week_panel.dart';
import 'do_this_next_section.dart';
import 'home_healthy_routes.dart';

/// The tabbed main screen (kit 2.2) and its offline form (kit 2.29): hero,
/// "Do this next" when exactly one task is overdue, banners, quick actions
/// and the Coming up / Insights / Done panel.
class HomeHealthyBody extends ConsumerWidget {
  const HomeHealthyBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  /// Banners stacked under the hero at most (preflight C5).
  static const int maxBanners = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final s = snapshot;
    final hidden = ref.watch(
      homeSessionProvider.select((x) => x.hiddenBannerIds),
    );
    final banners = [
      for (final b in s.banners)
        if (!hidden.contains(b.id)) b,
    ].take(maxBanners).toList();
    final gap = SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap));
    final address = s.address;
    void openHome() => context.push(AppRoutes.homeProfile);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHero(
          score: HomeScoreService.display(s.score),
          rings: HomeScoreService.ringFractions(s.score),
          eyebrow: address == null
              ? HomeCopy.heroEyebrow
              : '${HomeCopy.heroEyebrow} · ${address.toUpperCase()}',
          homeSuffix: HomeFormat.homeSuffix(s.counts),
          aging: s.counts.aging,
          dimMaintenance: s.overdue.isNotEmpty,
          onOpenHealth: openHome,
          onOpenHome: openHome,
        ),
        // Also built offline with nothing overdue: an offline check-off keeps
        // its card until Undo or reconnect.
        DoThisNextSection(
          key: const ValueKey('do-this-next'),
          task: s.overdue.length == 1 ? s.overdue.first : null,
          today: s.now,
          online: s.online,
          moreLabel: s.moreLabel,
          onMore: () => HomeHealthyRoutes.open(
            context,
            banners.isEmpty
                ? AppRoutes.maintenance
                : HomeHealthyRoutes.banner(banners.first.kind),
          ),
        ),
        for (final b in banners) ...[
          gap,
          HomeBannerCard(
            banner: b,
            onTap: () => HomeHealthyRoutes.open(
              context,
              HomeHealthyRoutes.banner(b.kind),
            ),
            onHide: () =>
                ref.read(homeSessionProvider.notifier).hideBanner(b.id),
          ),
        ],
        gap,
        HomeQuickActions(
          offline: !s.online,
          onOfflineTap: (text) => SnackbarService.showInfo(context, text),
          onScan: () => context.push(AppRoutes.homeScan),
          onEmergency: () => context.push(AppRoutes.emergency),
          onAddTask: () => context.push(AppRoutes.maintenanceCreate),
        ),
        gap,
        ThisWeekPanel(
          snapshot: s,
          onTask: (t) => context.push(HomeHealthyRoutes.taskDetail(t.id)),
          onSeeAllTasks: () => context.go(AppRoutes.maintenance),
          onInsight: (i) => HomeHealthyRoutes.open(
            context,
            HomeHealthyRoutes.insight(i.kind),
          ),
          onDone: (d) => context.push(HomeHealthyRoutes.taskDetail(d.taskId)),
        ),
      ],
    );
  }
}
