import '../../core/router/app_router.dart';

/// Locations of the contractor, document and note screens, filled from the
/// [AppRoutes] patterns.
abstract final class ProjectPeopleRoutes {
  static String _fill(String pattern, Map<String, String> params) {
    var out = pattern;
    params.forEach((k, v) => out = out.replaceFirst(':$k', v));
    return out;
  }

  static String project(String projectId) =>
      _fill(AppRoutes.projectDetail, {'projectId': projectId});

  static String phases(String projectId) =>
      _fill(AppRoutes.projectPhases, {'projectId': projectId});

  static String contractors(String projectId) =>
      _fill(AppRoutes.projectContractors, {'projectId': projectId});

  static String contractor(String projectId, String contractorId) => _fill(
        AppRoutes.projectContractorDetail,
        {'projectId': projectId, 'contractorId': contractorId},
      );

  static String documents(String projectId) =>
      _fill(AppRoutes.projectDocuments, {'projectId': projectId});

  static String linkDocuments(String projectId) =>
      _fill(AppRoutes.projectDocumentsLink, {'projectId': projectId});

  static String notes(String projectId) =>
      _fill(AppRoutes.projectNotes, {'projectId': projectId});

  static String document(String documentId) =>
      _fill(AppRoutes.documentDetail, {'documentId': documentId});
}
