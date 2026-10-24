import 'project.dart';
import 'project_budget_summary.dart';
import 'project_phase.dart';

/// Everything a Projects list card needs, loaded in one pass.
class ProjectOverview {
  const ProjectOverview({
    required this.project,
    this.phases = const [],
    this.budget,
    this.contractorNames = const [],
    this.coverUrl,
  });

  final Project project;

  /// Live (not deleted) phases sorted by `sort_order`, skipped ones included.
  final List<ProjectPhase> phases;

  /// Totals and per-category lines; null when the project has no money data.
  final ProjectBudgetSummary? budget;

  /// Contact and company names, for client-side search.
  final List<String> contractorNames;

  /// Signed URL of the cover photo (thumbnail-sized use only).
  final String? coverUrl;

  String get id => project.id;
}

/// A project a contact worked on (Sprint 4 "Work at your home").
class ContactProjectLink {
  const ContactProjectLink({
    required this.projectId,
    required this.projectName,
    required this.status,
    required this.projectContractorId,
    this.role,
    this.startDate,
    this.endDate,
  });

  final String projectId;
  final String projectName;
  final String status;
  final String projectContractorId;
  final String? role;

  /// Actual dates when known, else planned.
  final DateTime? startDate;
  final DateTime? endDate;
}
