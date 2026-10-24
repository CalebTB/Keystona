import '../models/project_contractor.dart';
import '../models/project_payment.dart';

/// Data access for the contractors on a project, drawn from the shared
/// Emergency contact pool (`emergency_contacts`), and their payments.
///
/// Contractors, payments, documents and the like are HARD deleted; Undo
/// re-inserts the row (see the `restore*` methods). Payments are separate
/// from budget items: an "Other payment" is an expense in
/// `ProjectBudgetRepository`.
abstract interface class ProjectContractorsRepository {
  /// Contractors of the project with their contact's name, phone, e-mail and
  /// company, oldest first.
  Future<List<ProjectContractor>> listContractors(String projectId);

  Future<ProjectContractor?> getContractor(String projectContractorId);

  /// Links a contact from the pool to the project (one link per contact).
  Future<ProjectContractor> linkContact(
    String projectId,
    String contactId, {
    String? role,
    String? phaseId,
    double? contractAmount,
    String? foundVia,
  });

  /// Updates the given columns of the link (snake_case: `role`, `phase_id`,
  /// `contract_amount`, `site_days`, `site_hours`, `site_notes`,
  /// `insurance_expires_on`, `license_checked_on`, `found_via`,
  /// `linked_document_id`, ...). Never `id`, `user_id`, `project_id`,
  /// `contact_id`.
  Future<ProjectContractor> updateContractor(
    String projectContractorId,
    Map<String, dynamic> data,
  );

  /// Stars 1-5 (null clears) and optional private notes.
  Future<ProjectContractor> setRating(
    String projectContractorId,
    int? rating, {
    String? reviewNotes,
  });

  /// Removes the contractor from the project (hard delete; payments go too).
  Future<void> removeContractor(String projectContractorId);

  /// Undo of [removeContractor]: re-inserts the link with its old id and the
  /// payments it had.
  Future<ProjectContractor> restoreContractor(
    ProjectContractor removed,
    List<ProjectPayment> payments,
  );

  /// Every payment of the project's contractors (list totals).
  Future<List<ProjectPayment>> paymentsForProject(String projectId);

  /// Payments of one contractor, by due date then creation.
  Future<List<ProjectPayment>> paymentsFor(String projectContractorId);

  Future<ProjectPayment> addPayment(
    String projectContractorId, {
    required String label,
    required double amount,
    DateTime? dueOn,
    DateTime? paidOn,
    String? method,
    String? receiptDocumentId,
  });

  Future<ProjectPayment> updatePayment(
    String paymentId,
    Map<String, dynamic> data,
  );

  /// Marks paid on [paidOn] (default today).
  Future<ProjectPayment> markPaid(
    String paymentId, {
    DateTime? paidOn,
    String? method,
  });

  /// Undo of [markPaid].
  Future<ProjectPayment> markUnpaid(String paymentId);

  Future<void> deletePayment(String paymentId);

  /// Undo of [deletePayment] (re-insert with the old id).
  Future<ProjectPayment> restorePayment(ProjectPayment payment);

  /// The same contact on other projects ("Also did").
  Future<List<ProjectContractor>> otherJobsForContact(
    String contactId, {
    String? excludeProjectId,
  });
}
