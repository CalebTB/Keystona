import '../../../core/router/app_router.dart';

/// Concrete locations for the Emergency routes that take a parameter.
abstract final class EmergencyPaths {
  static String shutoff(String utilityType) =>
      AppRoutes.emergencyShutoffDetail.replaceFirst(':type', utilityType);

  static String contact(String contactId) =>
      AppRoutes.emergencyContactDetail.replaceFirst(':contactId', contactId);
}
