import '../../../core/router/app_router.dart';

/// Concrete paths for the parameterised project routes.
abstract final class ProjectRoutes {
  static String detail(String projectId) =>
      AppRoutes.projectDetail.replaceFirst(':projectId', projectId);

  static String edit(String projectId) =>
      AppRoutes.projectsEdit.replaceFirst(':projectId', projectId);

  static String finished(String projectId) =>
      AppRoutes.projectFinished.replaceFirst(':projectId', projectId);

  static String phases(String projectId) =>
      AppRoutes.projectPhases.replaceFirst(':projectId', projectId);

  static String budget(String projectId) =>
      AppRoutes.projectBudget.replaceFirst(':projectId', projectId);

  static String photos(String projectId) =>
      AppRoutes.projectPhotos.replaceFirst(':projectId', projectId);

  static String notes(String projectId) =>
      AppRoutes.projectNotes.replaceFirst(':projectId', projectId);

  static String pairDetail(String projectId, String pairId) => AppRoutes
      .projectPairDetail
      .replaceFirst(':projectId', projectId)
      .replaceFirst(':pairId', pairId);

  /// A finished project opens the finished screen, the rest the detail.
  static String open(String projectId, {required bool finished}) =>
      finished ? ProjectRoutes.finished(projectId) : detail(projectId);
}
