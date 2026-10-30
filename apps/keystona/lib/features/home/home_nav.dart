import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';

import '../../core/router/app_router.dart';
import 'models/home_snapshot.dart';

/// Where Home taps go. Every route is an `AppRoutes` constant.
abstract final class HomeNav {
  static void task(BuildContext context, String taskId) => context.push(
    AppRoutes.maintenanceTaskDetail.replaceFirst(':taskId', taskId),
  );

  /// A tab switch, so `go`.
  static void tasksTab(BuildContext context) =>
      context.go(AppRoutes.maintenance);

  static void homeProfile(BuildContext context) =>
      context.push(AppRoutes.homeProfile);

  static void scan(BuildContext context) => context.push(AppRoutes.homeScan);

  static void emergency(BuildContext context) =>
      context.push(AppRoutes.emergency);

  static void addTask(BuildContext context) =>
      context.push(AppRoutes.maintenanceCreate);

  /// The banner's target; the freeze banner has none yet.
  static void banner(BuildContext context, HomeBanner banner) {
    switch (banner.kind) {
      case HomeBannerKind.insurance:
        context.push(AppRoutes.emergencyInsurance);
      case HomeBannerKind.emergency:
        context.push(AppRoutes.emergency);
      case HomeBannerKind.freeze:
        break; // note: no weather detail screen yet
    }
  }

  static void insight(BuildContext context, HomeInsight insight) {
    final route = switch (insight.kind) {
      HomeInsightKind.lifespan => AppRoutes.homeLifespan,
      HomeInsightKind.documents => AppRoutes.documents,
      HomeInsightKind.seasonal => AppRoutes.maintenance,
      HomeInsightKind.emergency => AppRoutes.emergency,
      HomeInsightKind.paused => AppRoutes.homeReminders,
      HomeInsightKind.warranty => AppRoutes.homeAppliances,
      HomeInsightKind.celebration => AppRoutes.maintenance,
    };
    if (route == AppRoutes.maintenance) {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  static void away(BuildContext context, AwayItem item) {
    final route = switch (item.kind) {
      AwayKind.task => AppRoutes.maintenanceTaskDetail.replaceFirst(
        ':taskId',
        item.id,
      ),
      AwayKind.warranty => AppRoutes.homeApplianceDetail.replaceFirst(
        ':applianceId',
        item.id,
      ),
      AwayKind.project => AppRoutes.projectDetail.replaceFirst(
        ':projectId',
        item.id,
      ),
    };
    context.push(route);
  }
}
