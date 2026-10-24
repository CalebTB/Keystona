import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../services/project_budget_service.dart';
import '../services/project_plan_service.dart';
import 'project_contractors_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectContractorsRepository
    implements ProjectContractorsRepository {
  SupabaseProjectContractorsRepository(this._ctx);

  final ProjectsContext _ctx;

  ProjectContractor _fromRow(Map<String, dynamic> row) {
    final contact = (row['emergency_contacts'] as Map<String, dynamic>?) ?? {};
    return ProjectContractor.fromJson({
      ...row,
      'contact_name': contact['name'] ?? 'Unknown',
      'contact_phone': contact['phone_primary'],
      'contact_email': contact['email'],
      'contact_company': contact['company_name'],
    });
  }

  @override
  Future<List<ProjectContractor>> listContractors(String projectId) async {
    final rows = await _ctx.client
        .from('project_contractors')
        .select(ProjectsColumns.contractorWithContact)
        .eq('project_id', projectId)
        .order('created_at', ascending: true);
    return ProjectsContext.rows(rows).map(_fromRow).toList();
  }

  @override
  Future<ProjectContractor?> getContractor(String projectContractorId) async {
    final row = await _ctx.client
        .from('project_contractors')
        .select(ProjectsColumns.contractorWithContact)
        .eq('id', projectContractorId)
        .maybeSingle();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<ProjectContractor> linkContact(
    String projectId,
    String contactId, {
    String? role,
    String? phaseId,
    double? contractAmount,
    String? foundVia,
  }) async {
    final row = await _ctx.client
        .from('project_contractors')
        .insert({
          'project_id': projectId,
          'contact_id': contactId,
          'user_id': _ctx.userId(),
          'role': ?role,
          'phase_id': ?phaseId,
          'contract_amount': ?contractAmount,
          'found_via': ?foundVia,
        })
        .select(ProjectsColumns.contractorWithContact)
        .single();
    return _fromRow(row);
  }

  static const _protected = {'id', 'user_id', 'project_id', 'contact_id'};

  @override
  Future<ProjectContractor> updateContractor(
    String projectContractorId,
    Map<String, dynamic> data,
  ) async {
    final row = await _ctx.client
        .from('project_contractors')
        .update(normalizeWrite({
          for (final e in data.entries)
            if (!_protected.contains(e.key)) e.key: e.value,
        }))
        .eq('id', projectContractorId)
        .select(ProjectsColumns.contractorWithContact)
        .single();
    return _fromRow(row);
  }

  @override
  Future<ProjectContractor> setRating(
    String projectContractorId,
    int? rating, {
    String? reviewNotes,
  }) =>
      updateContractor(projectContractorId, {
        'rating': rating,
        'review_notes': ?reviewNotes,
      });

  @override
  Future<void> removeContractor(String projectContractorId) async {
    await _ctx.client
        .from('project_contractors')
        .delete()
        .eq('id', projectContractorId);
  }

  @override
  Future<ProjectContractor> restoreContractor(
    ProjectContractor removed,
    List<ProjectPayment> payments,
  ) async {
    final row = await _ctx.client
        .from('project_contractors')
        .insert(normalizeWrite({
          'id': removed.id,
          'project_id': removed.projectId,
          'contact_id': removed.contactId,
          'user_id': _ctx.userId(),
          'role': removed.role,
          'contract_amount': removed.contractAmount,
          'amount_paid': removed.amountPaid ?? 0,
          'rating': removed.rating,
          'review_notes': removed.reviewNotes,
          'phase_id': removed.phaseId,
          'site_days': removed.siteDays,
          'site_hours': removed.siteHours,
          'site_notes': removed.siteNotes,
          'insurance_expires_on': removed.insuranceExpiresOn,
          'license_checked_on': removed.licenseCheckedOn,
          'found_via': removed.foundVia,
          'linked_document_id': removed.linkedDocumentId,
        }))
        .select(ProjectsColumns.contractorWithContact)
        .single();
    for (final p in payments) {
      await restorePayment(p);
    }
    return _fromRow(row);
  }

  @override
  Future<List<ProjectPayment>> paymentsForProject(String projectId) async {
    final rows = await _ctx.client
        .from('project_contractor_payments')
        .select(ProjectsColumns.payment)
        .eq('project_id', projectId)
        .order('due_on', ascending: true, nullsFirst: false)
        .order('created_at', ascending: true);
    return ProjectsContext.rows(rows).map(ProjectPayment.fromJson).toList();
  }

  @override
  Future<List<ProjectPayment>> paymentsFor(String projectContractorId) async {
    final rows = await _ctx.client
        .from('project_contractor_payments')
        .select(ProjectsColumns.payment)
        .eq('project_contractor_id', projectContractorId)
        .order('due_on', ascending: true, nullsFirst: false)
        .order('created_at', ascending: true);
    return ProjectsContext.rows(rows).map(ProjectPayment.fromJson).toList();
  }

  @override
  Future<ProjectPayment> addPayment(
    String projectContractorId, {
    required String label,
    required double amount,
    DateTime? dueOn,
    DateTime? paidOn,
    String? method,
    String? receiptDocumentId,
  }) async {
    final owner = await _ctx.client
        .from('project_contractors')
        .select('project_id')
        .eq('id', projectContractorId)
        .single();
    final row = await _ctx.client
        .from('project_contractor_payments')
        .insert(normalizeWrite({
          'project_id': owner['project_id'],
          'project_contractor_id': projectContractorId,
          'user_id': _ctx.userId(),
          'label': label,
          'amount': amount,
          'due_on': dueOn,
          'paid_on': paidOn,
          'method': method,
          'receipt_document_id': receiptDocumentId,
        }))
        .select(ProjectsColumns.payment)
        .single();
    final payment = ProjectPayment.fromJson(row);
    await _syncPaid(payment.projectContractorId);
    return payment;
  }

  static const _protectedPayment = {
    'id',
    'user_id',
    'project_id',
    'project_contractor_id',
  };

  @override
  Future<ProjectPayment> updatePayment(
    String paymentId,
    Map<String, dynamic> data,
  ) async {
    final row = await _ctx.client
        .from('project_contractor_payments')
        .update(normalizeWrite({
          for (final e in data.entries)
            if (!_protectedPayment.contains(e.key)) e.key: e.value,
        }))
        .eq('id', paymentId)
        .select(ProjectsColumns.payment)
        .single();
    final payment = ProjectPayment.fromJson(row);
    await _syncPaid(payment.projectContractorId);
    return payment;
  }

  @override
  Future<ProjectPayment> markPaid(
    String paymentId, {
    DateTime? paidOn,
    String? method,
  }) =>
      updatePayment(paymentId, {
        'paid_on': paidOn ?? ProjectPlanService.dateOnly(DateTime.now()),
        'method': ?method,
      });

  @override
  Future<ProjectPayment> markUnpaid(String paymentId) =>
      updatePayment(paymentId, {'paid_on': null});

  @override
  Future<void> deletePayment(String paymentId) async {
    final row = await _ctx.client
        .from('project_contractor_payments')
        .delete()
        .eq('id', paymentId)
        .select('project_contractor_id')
        .maybeSingle();
    if (row != null) await _syncPaid(row['project_contractor_id'] as String);
  }

  @override
  Future<ProjectPayment> restorePayment(ProjectPayment payment) async {
    final row = await _ctx.client
        .from('project_contractor_payments')
        .insert(normalizeWrite({
          'id': payment.id,
          'project_id': payment.projectId,
          'project_contractor_id': payment.projectContractorId,
          'user_id': _ctx.userId(),
          'label': payment.label,
          'amount': payment.amount,
          'due_on': payment.dueOn,
          'paid_on': payment.paidOn,
          'method': payment.method,
          'receipt_document_id': payment.receiptDocumentId,
        }))
        .select(ProjectsColumns.payment)
        .single();
    final restored = ProjectPayment.fromJson(row);
    await _syncPaid(restored.projectContractorId);
    return restored;
  }

  /// Keeps `project_contractors.amount_paid` equal to the paid payments.
  Future<void> _syncPaid(String projectContractorId) async {
    try {
      final rows = await _ctx.client
          .from('project_contractor_payments')
          .select('amount, paid_on')
          .eq('project_contractor_id', projectContractorId);
      final paid = ProjectBudgetService.sum([
        for (final r in ProjectsContext.rows(rows))
          if (r['paid_on'] != null) (r['amount'] as num).toDouble(),
      ]);
      await _ctx.client
          .from('project_contractors')
          .update({'amount_paid': paid}).eq('id', projectContractorId);
    } catch (_) {
      // note: the figure is recomputed on the next payment change.
    }
  }

  @override
  Future<List<ProjectContractor>> otherJobsForContact(
    String contactId, {
    String? excludeProjectId,
  }) async {
    var query = _ctx.client
        .from('project_contractors')
        .select(ProjectsColumns.contractorWithContact)
        .eq('contact_id', contactId);
    if (excludeProjectId != null) {
      query = query.neq('project_id', excludeProjectId);
    }
    final rows = await query.order('created_at', ascending: false);
    return ProjectsContext.rows(rows).map(_fromRow).toList();
  }
}
