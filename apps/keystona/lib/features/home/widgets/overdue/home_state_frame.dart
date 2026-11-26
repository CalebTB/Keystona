import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../home_copy.dart';
import '../../home_nav.dart';
import '../../models/home_snapshot.dart';
import '../../services/home_format.dart';
import '../../services/home_score_service.dart';
import '../banners/home_banner_stack.dart';
import '../shared/home_hero.dart';
import '../shared/home_quick_actions.dart';
import '../shared/this_week_panel.dart';

/// Everything under the header for a problem state, in the kit's order: hero,
/// the state's [block] (overdue card or "While you were away"), banners,
/// [afterBanners] (Catch up), quick actions and the This week panel. The page
/// supplies the horizontal padding.
class HomeStateFrame extends StatelessWidget {
  const HomeStateFrame({
    super.key,
    required this.snapshot,
    this.block,
    this.afterBanners,
  });

  final HomeSnapshot snapshot;
  final Widget? block;
  final Widget? afterBanners;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap));
    final s = snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHero(
          score: HomeScoreService.display(s.score),
          rings: HomeScoreService.ringFractions(s.score),
          eyebrow: _eyebrow(s),
          homeSuffix: HomeFormat.homeSuffix(s.counts),
          aging: s.counts.aging,
          dimMaintenance: s.overdue.isNotEmpty,
          onOpenHealth: () => HomeNav.homeProfile(context),
          onOpenHome: () => HomeNav.homeProfile(context),
        ),
        gap,
        if (block != null) ...[block!, gap],
        HomeBannerStack(banners: s.banners),
        if (afterBanners != null) ...[afterBanners!, gap],
        HomeQuickActions(
          onScan: () => HomeNav.scan(context),
          onEmergency: () => HomeNav.emergency(context),
          onAddTask: () => HomeNav.addTask(context),
          offline: !s.online,
          onOfflineTap: (text) => SnackbarService.showInfo(context, text),
        ),
        gap,
        ThisWeekPanel(
          snapshot: s,
          onTask: (t) => HomeNav.task(context, t.id),
          onSeeAllTasks: () => HomeNav.tasksTab(context),
          onInsight: (i) => HomeNav.insight(context, i),
          onDone: (d) => HomeNav.task(context, d.taskId),
        ),
      ],
    );
  }

  static String _eyebrow(HomeSnapshot s) {
    final address = s.address;
    return address == null || address.isEmpty
        ? HomeCopy.heroEyebrow
        : '${HomeCopy.heroEyebrow} · ${address.toUpperCase()}';
  }
}
