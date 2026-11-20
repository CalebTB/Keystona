import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../models/home_snapshot.dart';
import '../../models/home_task.dart';

/// Where the taps of the setup states go. Existing routes only.
abstract final class SetupNavigation {
  static String _withId(String route, String param, String id) =>
      route.replaceFirst(':$param', id);

  /// Route of a checklist step. Without a home every step starts with adding
  /// the home (systems, documents and shutoffs all need one). Systems go to
  /// the add form until the first one exists, then to the list.
  static String stepRoute(SetupStep step, {bool hasHome = true}) =>
      hasHome ? _stepRoute(step) : AppRoutes.onboardingProperty;

  static String _stepRoute(SetupStep step) => switch (step.id) {
    SetupStepId.systems =>
      step.done ? AppRoutes.homeSystems : AppRoutes.homeSystemsAdd,
    SetupStepId.reminders => AppRoutes.maintenanceReview,
    SetupStepId.shutoffs => AppRoutes.emergency,
    SetupStepId.document => AppRoutes.documentsUpload,
  };

  static void openStep(
    BuildContext context,
    SetupStep step, {
    required bool hasHome,
  }) => context.push(stepRoute(step, hasHome: hasHome));

  static void openHome(BuildContext context) => context.go(AppRoutes.home);

  static void openHomeProfile(BuildContext context) =>
      context.push(AppRoutes.homeProfile);

  static void openScan(BuildContext context) =>
      context.push(AppRoutes.homeScan);

  static void openEmergency(BuildContext context) =>
      context.push(AppRoutes.emergency);

  static void openAddTask(BuildContext context) =>
      context.push(AppRoutes.maintenanceCreate);

  static void openTask(BuildContext context, String taskId) =>
      context.push(_withId(AppRoutes.maintenanceTaskDetail, 'taskId', taskId));

  static void openAllTasks(BuildContext context) =>
      context.push(AppRoutes.maintenanceAll);

  static void openInsight(BuildContext context, HomeInsight insight) {
    final route = switch (insight.kind) {
      HomeInsightKind.emergency => AppRoutes.emergency,
      HomeInsightKind.lifespan => AppRoutes.homeLifespan,
      HomeInsightKind.documents => AppRoutes.documentsExpiring,
      HomeInsightKind.paused => AppRoutes.homeReminders,
      HomeInsightKind.warranty => AppRoutes.homeProfile,
      HomeInsightKind.seasonal ||
      HomeInsightKind.celebration => AppRoutes.maintenanceAll,
    };
    context.push(route);
  }

  static void openDoneTask(BuildContext context, HomeDoneTask task) =>
      openTask(context, task.taskId);
}
