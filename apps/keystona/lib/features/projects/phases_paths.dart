import '../../core/router/app_router.dart';

/// Concrete locations of the phase screens (the `AppRoutes` constants filled
/// in), so screens never build route strings by hand.
abstract final class PhasesPaths {
  static String list(String projectId) =>
      AppRoutes.projectPhases.replaceFirst(':projectId', projectId);

  static String create(String projectId) =>
      AppRoutes.projectPhaseCreate.replaceFirst(':projectId', projectId);

  static String edit(String projectId, String phaseId) => AppRoutes
      .projectPhaseEdit
      .replaceFirst(':projectId', projectId)
      .replaceFirst(':phaseId', phaseId);

  static String detail(String projectId) =>
      AppRoutes.projectDetail.replaceFirst(':projectId', projectId);
}
