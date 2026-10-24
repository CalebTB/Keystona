import '../../core/router/app_router.dart';

/// Concrete locations of the photo screens (the `AppRoutes` constants filled
/// in), so screens never build route strings by hand.
abstract final class PhotoPaths {
  static String photos(String projectId) =>
      AppRoutes.projectPhotos.replaceFirst(':projectId', projectId);

  static String detail(String projectId) =>
      AppRoutes.projectDetail.replaceFirst(':projectId', projectId);

  static String pairNew(String projectId) =>
      AppRoutes.projectPairNew.replaceFirst(':projectId', projectId);

  static String pair(String projectId, String pairId) => AppRoutes
      .projectPairDetail
      .replaceFirst(':projectId', projectId)
      .replaceFirst(':pairId', pairId);

  static String pairEdit(String projectId, String pairId) => AppRoutes
      .projectPairEdit
      .replaceFirst(':projectId', projectId)
      .replaceFirst(':pairId', pairId);
}
