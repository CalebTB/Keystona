import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../models/home_snapshot.dart';

/// Where taps on the healthy Home screen go. Tab destinations use `go`,
/// everything else `push`.
abstract final class HomeHealthyRoutes {
  static String taskDetail(String taskId) =>
      AppRoutes.maintenanceTaskDetail.replaceFirst(':taskId', taskId);

  /// The destination of an insight card (by what produced it).
  static String insight(HomeInsightKind kind) => switch (kind) {
    HomeInsightKind.lifespan => AppRoutes.homeLifespan,
    HomeInsightKind.documents => AppRoutes.documentsExpiring,
    HomeInsightKind.emergency => AppRoutes.emergency,
    HomeInsightKind.warranty => AppRoutes.homeAppliances,
    HomeInsightKind.seasonal ||
    HomeInsightKind.paused ||
    HomeInsightKind.celebration => AppRoutes.maintenance,
  };

  static String banner(HomeBannerKind kind) => switch (kind) {
    HomeBannerKind.insurance => AppRoutes.emergencyInsurance,
    HomeBannerKind.emergency || HomeBannerKind.freeze => AppRoutes.emergency,
  };

  /// Tasks is a tab: switch to it instead of stacking a page.
  static bool isTab(String route) => route == AppRoutes.maintenance;

  static void open(BuildContext context, String route) =>
      isTab(route) ? context.go(route) : context.push(route);
}
