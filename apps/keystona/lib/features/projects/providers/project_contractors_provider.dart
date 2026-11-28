import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../emergency/models/emergency_contact.dart';
import '../../emergency/providers/emergency_repository_provider.dart';
import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../repositories/project_contractors_repository.dart';
import 'project_contractors_repository_provider.dart';
import 'projects_repository_provider.dart';

part 'project_contractors_provider.g.dart';

/// The contractors of a project with their payments, loaded together.
class ContractorsData {
  const ContractorsData({required this.contractors, required this.payments});

  final List<ProjectContractor> contractors;
  final List<ProjectPayment> payments;

  ProjectContractor? contractor(String id) {
    for (final c in contractors) {
      if (c.id == id) return c;
    }
    return null;
  }

  ContractorsData copyWith({
    List<ProjectContractor>? contractors,
    List<ProjectPayment>? payments,
  }) => ContractorsData(
    contractors: contractors ?? this.contractors,
    payments: payments ?? this.payments,
  );
}

/// What a removed contractor took with it, so Undo can put it all back.
class RemovedContractor {
  const RemovedContractor(this.contractor, this.payments);

  final ProjectContractor contractor;
  final List<ProjectPayment> payments;
}

/// Contractors and payments of one project, with optimistic writes.
///
/// A failed write puts the old data back and rethrows; the screen shows the
/// snackbar. Payments are not budget items: nothing here touches the budget.
@riverpod
class ProjectContractorsNotifier extends _$ProjectContractorsNotifier {
  @override
  Future<ContractorsData> build(String projectId) async {
    final repo = ref.watch(projectContractorsRepositoryProvider);
    final results = await Future.wait([
      repo.listContractors(projectId),
      repo.paymentsForProject(projectId),
    ]);
    return ContractorsData(
      contractors: results[0] as List<ProjectContractor>,
      payments: results[1] as List<ProjectPayment>,
    );
  }

  /// Pull-to-refresh and retry; the old data stays on screen while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  ProjectContractorsRepository get _repo =>
      ref.read(projectContractorsRepositoryProvider);

  /// The loaded data; null once the provider is disposed (a write that finishes
  /// after its screen left must not touch `state`: Riverpod 3.4 throws).
  ContractorsData? get _data => ref.mounted ? state.value : null;

  void _set(ContractorsData data) {
    if (ref.mounted) state = AsyncData(data);
  }

  /// Runs [write] after showing [optimistic]; on failure restores the data
  /// from before and rethrows.
  Future<T> _optimistic<T>(
    ContractorsData Function(ContractorsData) optimistic,
    Future<T> Function() write,
  ) async {
    final before = _data;
    if (before == null) return write();
    _set(optimistic(before));
    try {
      return await write();
    } catch (_) {
      _set(before);
      rethrow;
    }
  }

  // ── Contractors ──────────────────────────────────────────────────────────

  /// Links a contact from the shared pool to this project.
  Future<ProjectContractor> link(String contactId, {String? role}) async {
    final created = await _repo.linkContact(projectId, contactId, role: role);
    final data = _data;
    if (data != null) {
      _set(data.copyWith(contractors: [...data.contractors, created]));
    }
    return created;
  }

  /// Saves the given columns (snake_case) of a contractor link.
  Future<ProjectContractor> edit(String id, Map<String, dynamic> data) async {
    final saved = await _repo.updateContractor(id, data);
    _replace(saved);
    return saved;
  }

  void _replace(ProjectContractor saved) {
    final data = _data;
    if (data == null) return;
    _set(
      data.copyWith(
        contractors: [
          for (final c in data.contractors)
            if (c.id == saved.id) saved else c,
        ],
      ),
    );
  }

  /// Stars 1-5 (null clears); shown before the write finishes.
  Future<void> setRating(String id, int? rating, {String? reviewNotes}) {
    return _optimistic(
      (d) => d.copyWith(
        contractors: [
          for (final c in d.contractors)
            if (c.id == id) c.copyWith(rating: rating) else c,
        ],
      ),
      () async {
        final saved = await _repo.setRating(
          id,
          rating,
          reviewNotes: reviewNotes,
        );
        _replace(saved);
      },
    );
  }

  /// Removes the contractor (hard delete); keep the result for Undo.
  Future<RemovedContractor> remove(String id) async {
    final data = _data;
    final contractor = data?.contractor(id);
    if (data == null || contractor == null) {
      throw StateError('Contractor is not loaded.');
    }
    final payments = [
      for (final p in data.payments)
        if (p.projectContractorId == id) p,
    ];
    await _optimistic(
      (d) => d.copyWith(
        contractors: [
          for (final c in d.contractors)
            if (c.id != id) c,
        ],
        payments: [
          for (final p in d.payments)
            if (p.projectContractorId != id) p,
        ],
      ),
      () => _repo.removeContractor(id),
    );
    return RemovedContractor(contractor, payments);
  }

  /// Undo of [remove].
  Future<void> restore(RemovedContractor removed) async {
    final back = await _repo.restoreContractor(
      removed.contractor,
      removed.payments,
    );
    final data = _data;
    if (data == null) return;
    _set(
      data.copyWith(
        contractors: [...data.contractors, back],
        payments: [...data.payments, ...removed.payments],
      ),
    );
  }

  // ── Payments ─────────────────────────────────────────────────────────────

  Future<ProjectPayment> addPayment(
    String contractorId, {
    required String label,
    required double amount,
    DateTime? dueOn,
    DateTime? paidOn,
    String? method,
  }) async {
    final created = await _repo.addPayment(
      contractorId,
      label: label,
      amount: amount,
      dueOn: dueOn,
      paidOn: paidOn,
      method: method,
    );
    final data = _data;
    if (data != null) {
      _set(data.copyWith(payments: [...data.payments, created]));
    }
    return created;
  }

  Future<ProjectPayment> editPayment(
    String id,
    Map<String, dynamic> values,
  ) async {
    final saved = await _repo.updatePayment(id, values);
    _replacePayment(saved);
    return saved;
  }

  void _replacePayment(ProjectPayment saved) {
    final data = _data;
    if (data == null) return;
    _set(
      data.copyWith(
        payments: [
          for (final p in data.payments)
            if (p.id == saved.id) saved else p,
        ],
      ),
    );
  }

  /// Marks a payment paid today; shown before the write finishes.
  Future<void> markPaid(String id, {DateTime? on}) {
    final day = on ?? DateTime.now();
    return _optimistic(
      (d) => d.copyWith(
        payments: [
          for (final p in d.payments)
            if (p.id == id) p.copyWith(paidOn: day) else p,
        ],
      ),
      () async => _replacePayment(await _repo.markPaid(id, paidOn: day)),
    );
  }

  /// Undo of [markPaid].
  Future<void> markUnpaid(String id) {
    return _optimistic(
      (d) => d.copyWith(
        payments: [
          for (final p in d.payments)
            if (p.id == id) p.copyWith(paidOn: null) else p,
        ],
      ),
      () async => _replacePayment(await _repo.markUnpaid(id)),
    );
  }

  /// Deletes a payment; keep it for Undo.
  Future<ProjectPayment> deletePayment(String id) async {
    final data = _data;
    final payment = data?.payments.where((p) => p.id == id).firstOrNull;
    if (payment == null) throw StateError('Payment is not loaded.');
    await _optimistic(
      (d) => d.copyWith(
        payments: [
          for (final p in d.payments)
            if (p.id != id) p,
        ],
      ),
      () => _repo.deletePayment(id),
    );
    return payment;
  }

  /// Undo of [deletePayment].
  Future<void> restorePayment(ProjectPayment payment) async {
    final back = await _repo.restorePayment(payment);
    final data = _data;
    if (data == null) return;
    _set(data.copyWith(payments: [...data.payments, back]));
  }
}

/// The shared contact pool (Emergency contacts): the picker's list and the
/// "pinned in Emergency" flag.
@riverpod
Future<List<EmergencyContact>> contractorContactPool(Ref ref) =>
    ref.watch(emergencyRepositoryProvider).getContactsForPicker();

/// "Also did": other jobs of the same contact, as `Kitchen backsplash · 2025`.
@riverpod
Future<List<String>> contractorAlsoDid(
  Ref ref,
  String projectId,
  String contactId,
) async {
  final others = await ref
      .watch(projectContractorsRepositoryProvider)
      .otherJobsForContact(contactId, excludeProjectId: projectId);
  if (others.isEmpty) return const [];
  final ids = {for (final o in others) o.projectId};
  final jobs = await ref
      .watch(projectsRepositoryProvider)
      .projectsForContact(contactId);
  return [
    for (final j in jobs)
      if (ids.contains(j.projectId))
        (j.endDate ?? j.startDate) == null
            ? j.projectName
            : '${j.projectName} · ${(j.endDate ?? j.startDate)!.year}',
  ];
}
