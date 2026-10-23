import '../../../core/router/app_router.dart';

/// Concrete paths for the parameterised contact routes.
abstract final class ContactRoutes {
  static String detail(String contactId) => AppRoutes.emergencyContactDetail
      .replaceFirst(':contactId', contactId);

  static String edit(String contactId) =>
      AppRoutes.emergencyContactEdit.replaceFirst(':contactId', contactId);
}
