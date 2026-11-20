import 'dart:typed_data';

import 'package:keystona/features/projects/models/budget_category.dart';
import 'package:keystona/features/projects/models/photo_pair.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/models/project_budget_summary.dart';
import 'package:keystona/features/projects/models/project_contractor.dart';
import 'package:keystona/features/projects/models/project_document_link.dart';
import 'package:keystona/features/projects/models/project_journal_note.dart';
import 'package:keystona/features/projects/models/project_overview.dart';
import 'package:keystona/features/projects/models/project_payment.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/models/project_photo.dart';
import 'package:keystona/features/projects/models/project_step.dart';
import 'package:keystona/features/projects/models/project_trip.dart';
import 'package:keystona/features/projects/repositories/project_budget_repository.dart';
import 'package:keystona/features/projects/repositories/project_contractors_repository.dart';
import 'package:keystona/features/projects/repositories/project_documents_repository.dart';
import 'package:keystona/features/projects/repositories/project_notes_repository.dart';
import 'package:keystona/features/projects/repositories/project_phases_repository.dart';
import 'package:keystona/features/projects/repositories/project_photos_repository.dart';
import 'package:keystona/features/projects/repositories/project_steps_repository.dart';
import 'package:keystona/features/projects/repositories/projects_repository.dart';
import 'package:keystona/features/projects/repositories/write_map.dart';
import 'package:keystona/features/projects/services/project_budget_service.dart';
import 'package:keystona/features/projects/services/project_limit.dart';
import 'package:keystona/features/projects/services/project_plan_service.dart';
import 'package:keystona/features/projects/services/project_status_service.dart';

/// In-memory Projects repositories for tests (like FakeEmergencyRepository).
///
/// Seed the public lists, then read them back to assert on writes. Set
/// [failWith] on a fake to make every call throw. Ids are generated as
/// `prefix-n`. Override `projectsRepositoryProvider`,
/// `projectPhasesRepositoryProvider`, `projectBudgetRepositoryProvider`, ...
/// with the matching fake.
abstract class _FakeBase {
  Object? failWith;
  int _seq = 0;

  static const fakeUserId = 'user-1';
  static const fakePropertyId = 'property-1';

  String _id(String prefix) => '$prefix-${++_seq}';

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  DateTime get _now => DateTime.now();
}

T _patch<T>(
  Map<String, dynamic> base,
  Map<String, dynamic> data,
  T Function(Map<String, dynamic>) fromJson,
) =>
    fromJson({
      ...base,
      ...{
        for (final e in normalizeWrite(data).entries) e.key: e.value,
      },
    });

// ── Projects ────────────────────────────────────────────────────────────────

class FakeProjectsRepository extends _FakeBase implements ProjectsRepository {
  FakeProjectsRepository({
    List<Project>? projects,
    Map<String, List<ProjectPhase>>? phases,
    Map<String, ProjectBudgetSummary>? budgets,
    List<ContactProjectLink>? contactLinks,
    this.isPremium = false,
  })  : projects = projects ?? [],
        phases = phases ?? {},
        budgets = budgets ?? {},
        contactLinks = contactLinks ?? [];

  /// Includes soft-deleted rows (`deletedAt != null`).
  final List<Project> projects;
  final Map<String, List<ProjectPhase>> phases;
  final Map<String, ProjectBudgetSummary> budgets;
  final List<ContactProjectLink> contactLinks;
  bool isPremium;

  /// Phases created by [createProject], by project id.
  final createdPhases = <String, List<NewPhaseDraft>>{};

  List<Project> get _live => [
        for (final p in projects)
          if (p.deletedAt == null) p,
      ];

  @override
  Future<List<Project>> listProjects() async {
    _check();
    return _live;
  }

  @override
  Future<List<ProjectOverview>> listOverviews() async {
    _check();
    return [
      for (final p in _live)
        ProjectOverview(
          project: p,
          phases: ProjectStatusService.live(phases[p.id] ?? const []),
          budget: budgets[p.id],
        ),
    ];
  }

  @override
  Future<Project?> getProject(String projectId) async {
    _check();
    return _live.where((p) => p.id == projectId).firstOrNull;
  }

  @override
  Future<int> countProjects() async {
    _check();
    return _live.length;
  }

  @override
  Future<Project> createProject({
    required String name,
    required String projectType,
    String? projectKind,
    String workType = 'mixed',
    String status = 'planning',
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? estimatedBudget,
    int cushionPercent = 0,
    String? systemId,
    String? applianceId,
    List<NewPhaseDraft> phases = const [],
  }) async {
    _check();
    if (ProjectLimit.isReached(count: _live.length, isPremium: isPremium)) {
      throw const ProjectLimitReachedException(ProjectLimit.free);
    }
    final now = _now;
    final project = Project(
      id: _id('project'),
      propertyId: _FakeBase.fakePropertyId,
      userId: _FakeBase.fakeUserId,
      name: name,
      description: description,
      projectType: projectType,
      projectKind: projectKind,
      status: status,
      workType: workType,
      estimatedBudget: estimatedBudget,
      plannedStartDate: plannedStartDate,
      plannedEndDate: plannedEndDate,
      systemId: systemId,
      applianceId: applianceId,
      phaseCount: phases.length,
      createdAt: now,
      updatedAt: now,
    );
    projects.insert(0, project);
    createdPhases[project.id] = phases;
    this.phases[project.id] = [
      for (var i = 0; i < phases.length; i++)
        ProjectPhase(
          id: _id('phase'),
          projectId: project.id,
          userId: _FakeBase.fakeUserId,
          name: phases[i].name,
          description: phases[i].description,
          sortOrder: i + 1,
          plannedStartDate: phases[i].plannedStartDate,
          plannedEndDate: phases[i].plannedEndDate,
          plannedBudget: phases[i].plannedBudget,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    return project;
  }

  int _indexOf(String projectId) {
    final i = projects.indexWhere((p) => p.id == projectId);
    if (i < 0) throw StateError('No project $projectId');
    return i;
  }

  @override
  Future<Project> updateProject(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _indexOf(projectId);
    final updated = _patch(projects[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'property_id'}.contains(e.key))
          e.key: e.value,
      'updated_at': _now,
    }, Project.fromJson);
    return projects[i] = updated;
  }

  @override
  Future<Project> setStatus(
    String projectId,
    String status, {
    DateTime? actualStartDate,
    DateTime? actualEndDate,
    bool clearActualEndDate = false,
  }) =>
      updateProject(projectId, {
        'status': status,
        'actual_start_date': ?actualStartDate,
        if (clearActualEndDate)
          'actual_end_date': null
        else
          'actual_end_date': ?actualEndDate,
      });

  @override
  Future<Project> finishProject(String projectId, {DateTime? on}) =>
      setStatus(projectId, 'completed',
          actualEndDate: on ?? ProjectPlanService.dateOnly(_now));

  @override
  Future<Project> reopenProject(String projectId,
          {String status = 'in_progress'}) =>
      setStatus(projectId, status, clearActualEndDate: true);

  @override
  Future<void> softDelete(String projectId) async {
    _check();
    final i = _indexOf(projectId);
    projects[i] = projects[i].copyWith(deletedAt: _now);
  }

  @override
  Future<Project> restore(String projectId) async {
    _check();
    final i = _indexOf(projectId);
    return projects[i] = Project.fromJson({
      ...projects[i].toJson(),
      'deleted_at': null,
    });
  }

  @override
  Future<void> setCoverPhoto(String projectId, String? storagePath) async {
    _check();
    final i = _indexOf(projectId);
    projects[i] = Project.fromJson({
      ...projects[i].toJson(),
      'cover_photo_path': storagePath,
    });
  }

  @override
  Future<List<ContactProjectLink>> projectsForContact(String contactId) async {
    _check();
    // note: seed [contactLinks] with the links of the contact under test.
    return List.of(contactLinks);
  }
}

// ── Phases ──────────────────────────────────────────────────────────────────

class FakeProjectPhasesRepository extends _FakeBase
    implements ProjectPhasesRepository {
  FakeProjectPhasesRepository({
    List<ProjectPhase>? phases,
    List<PhaseTemplate>? templates,
  })  : phases = phases ?? [],
        templates = templates ?? [];

  /// Includes soft-deleted rows.
  final List<ProjectPhase> phases;
  final List<PhaseTemplate> templates;

  @override
  Future<List<ProjectPhase>> listPhases(String projectId) async {
    _check();
    return ProjectStatusService.live(
        [for (final p in phases) if (p.projectId == projectId) p]);
  }

  int _nextOrder(String projectId) =>
      phases
          .where((p) => p.projectId == projectId)
          .fold<int>(0, (m, p) => p.sortOrder > m ? p.sortOrder : m) +
      1;

  ProjectPhase _make(String projectId, NewPhaseDraft d, int order,
      {String status = 'planning'}) {
    final now = _now;
    return ProjectPhase(
      id: _id('phase'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      name: d.name,
      description: d.description,
      status: status,
      sortOrder: order,
      plannedStartDate: d.plannedStartDate,
      plannedEndDate: d.plannedEndDate,
      plannedBudget: d.plannedBudget,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<ProjectPhase> addPhase(
    String projectId, {
    required String name,
    String? description,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    double? plannedBudget,
    String status = 'planning',
  }) async {
    _check();
    final phase = _make(
      projectId,
      NewPhaseDraft(
        name: name,
        description: description,
        plannedStartDate: plannedStartDate,
        plannedEndDate: plannedEndDate,
        plannedBudget: plannedBudget,
      ),
      _nextOrder(projectId),
      status: status,
    );
    phases.add(phase);
    return phase;
  }

  @override
  Future<List<ProjectPhase>> addPhases(
    String projectId,
    List<NewPhaseDraft> drafts,
  ) async {
    _check();
    final start = _nextOrder(projectId);
    final added = [
      for (var i = 0; i < drafts.length; i++) _make(projectId, drafts[i], start + i),
    ];
    phases.addAll(added);
    return added;
  }

  int _index(String phaseId) {
    final i = phases.indexWhere((p) => p.id == phaseId);
    if (i < 0) throw StateError('No phase $phaseId');
    return i;
  }

  @override
  Future<ProjectPhase> updatePhase(
    String phaseId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _index(phaseId);
    return phases[i] = _patch(phases[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id'}.contains(e.key))
          e.key: e.value,
      'updated_at': _now,
    }, ProjectPhase.fromJson);
  }

  @override
  Future<ProjectPhase> setPhaseStatus(String phaseId, String status) async {
    final current = phases[_index(phaseId)];
    final today = ProjectPlanService.dateOnly(_now);
    final data = <String, dynamic>{'status': status};
    switch (status) {
      case 'in_progress':
        if (current.actualStartDate == null) data['actual_start_date'] = today;
        data['actual_end_date'] = null;
      case 'completed':
        if (current.actualStartDate == null) data['actual_start_date'] = today;
        data['actual_end_date'] = today;
      case 'planning':
        data['actual_start_date'] = null;
        data['actual_end_date'] = null;
    }
    return updatePhase(phaseId, data);
  }

  @override
  Future<void> reorder(String projectId, List<String> orderedPhaseIds) async {
    _check();
    for (var i = 0; i < orderedPhaseIds.length; i++) {
      final index = _index(orderedPhaseIds[i]);
      phases[index] = phases[index].copyWith(sortOrder: i + 1);
    }
  }

  @override
  Future<void> softDeletePhase(String phaseId) async {
    _check();
    final i = _index(phaseId);
    phases[i] = phases[i].copyWith(deletedAt: _now);
  }

  @override
  Future<ProjectPhase> restorePhase(String phaseId) async {
    _check();
    final i = _index(phaseId);
    return phases[i] = ProjectPhase.fromJson({
      ...phases[i].toJson(),
      'deleted_at': null,
    });
  }

  @override
  Future<List<PhaseTemplate>> loadPhaseTemplates(String projectType) async {
    _check();
    return [for (final t in templates) if (t.projectType == projectType) t];
  }
}

// ── Budget ──────────────────────────────────────────────────────────────────

class FakeProjectBudgetRepository extends _FakeBase
    implements ProjectBudgetRepository {
  FakeProjectBudgetRepository({
    List<BudgetCategory>? categories,
    List<ProjectBudgetItem>? items,
    List<ProjectTrip>? trips,
    Map<String, double?>? totals,
  })  : categoryRows = categories ?? [],
        itemRows = items ?? [],
        tripRows = trips ?? [],
        totals = totals ?? {};

  final List<BudgetCategory> categoryRows;

  /// Includes soft-deleted rows.
  final List<ProjectBudgetItem> itemRows;
  final List<ProjectTrip> tripRows;

  /// `projects.estimated_budget` by project id.
  final Map<String, double?> totals;

  /// `moveBudget` calls, in order, as (from, to, amount).
  final moves = <(String, String, double)>[];

  List<ProjectBudgetItem> _live(String projectId) => [
        for (final i in itemRows)
          if (i.projectId == projectId && i.deletedAt == null) i,
      ];

  @override
  Future<ProjectBudgetSummary> summary(String projectId) async {
    _check();
    return ProjectBudgetService.summarize(
      total: totals[projectId],
      categories: [for (final c in categoryRows) if (c.projectId == projectId) c],
      items: _live(projectId),
    );
  }

  @override
  Future<List<BudgetCategory>> categories(String projectId) async {
    _check();
    return [for (final c in categoryRows) if (c.projectId == projectId) c];
  }

  @override
  Future<BudgetCategory> setCategoryBudget(
    String projectId,
    String category,
    double plannedAmount,
  ) async {
    _check();
    final now = _now;
    final i = categoryRows.indexWhere(
        (c) => c.projectId == projectId && c.category == category);
    if (i >= 0) {
      return categoryRows[i] =
          categoryRows[i].copyWith(plannedAmount: plannedAmount, updatedAt: now);
    }
    final row = BudgetCategory(
      id: _id('category'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      category: category,
      plannedAmount: plannedAmount,
      createdAt: now,
      updatedAt: now,
    );
    categoryRows.add(row);
    return row;
  }

  @override
  Future<List<ProjectBudgetItem>> items(
    String projectId, {
    String? category,
  }) async {
    _check();
    return [
      for (final i in _live(projectId))
        if (category == null || i.category == category) i,
    ]..sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
  }

  @override
  Future<ProjectBudgetItem> addExpense(
    String projectId, {
    required String name,
    required String category,
    required double amount,
    String? phaseId,
    double? quantity,
    String? unit,
    double? unitPrice,
    bool isReturn = false,
    bool isFee = false,
    String? vendor,
    DateTime? purchasedOn,
    bool isPaid = true,
    String? receiptDocumentId,
    double? estimatedCost,
    String? notes,
    String? tripId,
  }) async {
    _check();
    final now = _now;
    final item = ProjectBudgetItem(
      id: _id('item'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      name: name,
      category: category,
      estimatedCost: estimatedCost ?? 0,
      actualCost: isReturn ? -amount.abs() : amount,
      isPaid: isPaid,
      vendor: vendor,
      receiptDocumentId: receiptDocumentId,
      phaseId: phaseId,
      notes: notes,
      purchasedOn: purchasedOn ?? ProjectPlanService.dateOnly(now),
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      isReturn: isReturn,
      isFee: isFee,
      itemKey: ProjectBudgetService.itemKeyFor(name),
      tripId: tripId,
      createdAt: now,
      updatedAt: now,
    );
    itemRows.add(item);
    return item;
  }

  int _index(String itemId) {
    final i = itemRows.indexWhere((e) => e.id == itemId);
    if (i < 0) throw StateError('No item $itemId');
    return i;
  }

  @override
  Future<ProjectBudgetItem> updateExpense(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _index(itemId);
    final clean = {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id'}.contains(e.key)) e.key: e.value,
      'updated_at': _now,
    };
    if (clean['name'] is String) {
      clean['item_key'] = ProjectBudgetService.itemKeyFor(clean['name'] as String);
    }
    return itemRows[i] = _patch(itemRows[i].toJson(), clean, ProjectBudgetItem.fromJson);
  }

  @override
  Future<void> softDeleteItem(String itemId) async {
    _check();
    final i = _index(itemId);
    itemRows[i] = itemRows[i].copyWith(deletedAt: _now);
  }

  @override
  Future<ProjectBudgetItem> restoreItem(String itemId) async {
    _check();
    final i = _index(itemId);
    return itemRows[i] = ProjectBudgetItem.fromJson({
      ...itemRows[i].toJson(),
      'deleted_at': null,
    });
  }

  @override
  Future<ProjectBudgetItem> attachReceipt(String itemId, String documentId) =>
      updateExpense(itemId, {'receipt_document_id': documentId});

  @override
  Future<List<ProjectTrip>> trips(String projectId) async {
    _check();
    return [for (final t in tripRows) if (t.projectId == projectId) t]
      ..sort((a, b) => b.purchasedOn.compareTo(a.purchasedOn));
  }

  @override
  Future<ProjectTrip> tripFor(
    String projectId, {
    required String vendor,
    required DateTime purchasedOn,
  }) async {
    _check();
    final day = ProjectPlanService.dateOnly(purchasedOn);
    final existing = tripRows
        .where((t) =>
            t.projectId == projectId &&
            t.vendor == vendor.trim() &&
            ProjectPlanService.dateOnly(t.purchasedOn) == day)
        .firstOrNull;
    if (existing != null) return existing;
    final now = _now;
    final trip = ProjectTrip(
      id: _id('trip'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      vendor: vendor.trim(),
      purchasedOn: day,
      createdAt: now,
      updatedAt: now,
    );
    tripRows.add(trip);
    return trip;
  }

  @override
  Future<ProjectTrip> setTripReceipt(String tripId, String? documentId) async {
    _check();
    final i = tripRows.indexWhere((t) => t.id == tripId);
    return tripRows[i] = ProjectTrip.fromJson({
      ...tripRows[i].toJson(),
      'receipt_document_id': documentId,
    });
  }

  @override
  Future<void> moveBudget(
    String projectId, {
    required String from,
    required String to,
    required double amount,
  }) async {
    _check();
    if (amount <= 0) throw Exception('Amount must be positive');
    if (from == to) throw Exception('Pick two different categories');
    final fromRow = categoryRows
        .where((c) => c.projectId == projectId && c.category == from)
        .firstOrNull;
    if (fromRow == null || fromRow.plannedAmount < amount) {
      throw Exception('Not enough planned in that category');
    }
    await setCategoryBudget(
      projectId,
      from,
      ProjectBudgetService.round2(fromRow.plannedAmount - amount),
    );
    final toRow = categoryRows
        .where((c) => c.projectId == projectId && c.category == to)
        .firstOrNull;
    await setCategoryBudget(
      projectId,
      to,
      ProjectBudgetService.round2((toRow?.plannedAmount ?? 0) + amount),
    );
    moves.add((from, to, amount));
  }

  @override
  Future<BoughtBefore?> boughtBefore(String projectId, String name) async {
    _check();
    final key = ProjectBudgetService.itemKeyFor(name);
    final matches = _live(projectId)
        .where((i) => !i.isReturn && i.itemKey == key)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final last = matches.firstOrNull;
    if (last == null) return null;
    return BoughtBefore(
      name: last.name,
      unitPrice: last.unitPrice,
      unit: last.unit,
      vendor: last.vendor,
      purchasedOn: last.date,
      quantity: last.quantity,
    );
  }

  @override
  Future<void> syncActualSpent(String projectId) async => _check();

  @override
  Future<List<ScannedReceiptLine>> scanReceipt(Uint8List imageBytes) =>
      throw UnimplementedError('scanReceipt() implemented by issue #N');
}

// ── Contractors ─────────────────────────────────────────────────────────────

class FakeProjectContractorsRepository extends _FakeBase
    implements ProjectContractorsRepository {
  FakeProjectContractorsRepository({
    List<ProjectContractor>? contractors,
    List<ProjectPayment>? payments,
  })  : contractors = contractors ?? [],
        payments = payments ?? [];

  final List<ProjectContractor> contractors;
  final List<ProjectPayment> payments;

  /// Display fields given to contacts linked through [linkContact].
  final contactNames = <String, String>{};

  @override
  Future<List<ProjectContractor>> listContractors(String projectId) async {
    _check();
    return [for (final c in contractors) if (c.projectId == projectId) c];
  }

  @override
  Future<ProjectContractor?> getContractor(String projectContractorId) async {
    _check();
    return contractors.where((c) => c.id == projectContractorId).firstOrNull;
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
    _check();
    if (contractors
        .any((c) => c.projectId == projectId && c.contactId == contactId)) {
      throw Exception('Contact is already on this project');
    }
    final c = ProjectContractor(
      id: _id('pc'),
      projectId: projectId,
      contactId: contactId,
      userId: _FakeBase.fakeUserId,
      contactName: contactNames[contactId] ?? 'Contact',
      role: role,
      phaseId: phaseId,
      contractAmount: contractAmount,
      amountPaid: 0,
      foundVia: foundVia,
      createdAt: _now,
    );
    contractors.add(c);
    return c;
  }

  int _index(String id) {
    final i = contractors.indexWhere((c) => c.id == id);
    if (i < 0) throw StateError('No project contractor $id');
    return i;
  }

  @override
  Future<ProjectContractor> updateContractor(
    String projectContractorId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _index(projectContractorId);
    return contractors[i] = _patch(contractors[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id', 'contact_id'}.contains(e.key))
          e.key: e.value,
    }, ProjectContractor.fromJson);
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
    _check();
    contractors.removeWhere((c) => c.id == projectContractorId);
    payments.removeWhere((p) => p.projectContractorId == projectContractorId);
  }

  @override
  Future<ProjectContractor> restoreContractor(
    ProjectContractor removed,
    List<ProjectPayment> restoredPayments,
  ) async {
    _check();
    contractors.add(removed);
    payments.addAll(restoredPayments);
    return removed;
  }

  @override
  Future<List<ProjectPayment>> paymentsForProject(String projectId) async {
    _check();
    return [for (final p in payments) if (p.projectId == projectId) p];
  }

  @override
  Future<List<ProjectPayment>> paymentsFor(String projectContractorId) async {
    _check();
    return [
      for (final p in payments)
        if (p.projectContractorId == projectContractorId) p,
    ];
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
    _check();
    final owner = contractors[_index(projectContractorId)];
    final now = _now;
    final p = ProjectPayment(
      id: _id('payment'),
      projectId: owner.projectId,
      projectContractorId: projectContractorId,
      userId: _FakeBase.fakeUserId,
      label: label,
      amount: amount,
      dueOn: dueOn,
      paidOn: paidOn,
      method: method,
      receiptDocumentId: receiptDocumentId,
      createdAt: now,
      updatedAt: now,
    );
    payments.add(p);
    _syncPaid(projectContractorId);
    return p;
  }

  @override
  Future<ProjectPayment> updatePayment(
    String paymentId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = payments.indexWhere((p) => p.id == paymentId);
    if (i < 0) throw StateError('No payment $paymentId');
    final updated = payments[i] = _patch(payments[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id', 'project_contractor_id'}
            .contains(e.key))
          e.key: e.value,
      'updated_at': _now,
    }, ProjectPayment.fromJson);
    _syncPaid(updated.projectContractorId);
    return updated;
  }

  @override
  Future<ProjectPayment> markPaid(
    String paymentId, {
    DateTime? paidOn,
    String? method,
  }) =>
      updatePayment(paymentId, {
        'paid_on': paidOn ?? ProjectPlanService.dateOnly(_now),
        'method': ?method,
      });

  @override
  Future<ProjectPayment> markUnpaid(String paymentId) =>
      updatePayment(paymentId, {'paid_on': null});

  @override
  Future<void> deletePayment(String paymentId) async {
    _check();
    final p = payments.where((e) => e.id == paymentId).firstOrNull;
    payments.removeWhere((e) => e.id == paymentId);
    if (p != null) _syncPaid(p.projectContractorId);
  }

  @override
  Future<ProjectPayment> restorePayment(ProjectPayment payment) async {
    _check();
    payments.add(payment);
    _syncPaid(payment.projectContractorId);
    return payment;
  }

  void _syncPaid(String projectContractorId) {
    final i = contractors.indexWhere((c) => c.id == projectContractorId);
    if (i < 0) return;
    contractors[i] = contractors[i].copyWith(
      amountPaid: ProjectBudgetService.sum([
        for (final p in payments)
          if (p.projectContractorId == projectContractorId && p.isPaid) p.amount,
      ]),
    );
  }

  @override
  Future<List<ProjectContractor>> otherJobsForContact(
    String contactId, {
    String? excludeProjectId,
  }) async {
    _check();
    return [
      for (final c in contractors)
        if (c.contactId == contactId && c.projectId != excludeProjectId) c,
    ];
  }
}

// ── Photos ──────────────────────────────────────────────────────────────────

class FakeProjectPhotosRepository extends _FakeBase
    implements ProjectPhotosRepository {
  FakeProjectPhotosRepository({
    List<ProjectPhoto>? photos,
    List<PhotoPair>? pairs,
  })  : photos = photos ?? [],
        pairs = pairs ?? [];

  final List<ProjectPhoto> photos;
  final List<PhotoPair> pairs;

  /// Storage paths removed by [purgePhotoFiles].
  final purged = <String>[];

  ProjectPhoto _signed(ProjectPhoto p) => p.copyWith(
        signedUrl: 'https://fake.test/${p.storagePath}',
        signedThumbUrl: 'https://fake.test/${p.thumbnailPath ?? p.storagePath}',
      );

  @override
  Future<List<ProjectPhoto>> listPhotos(String projectId, {int? limit}) async {
    _check();
    final list = [for (final p in photos) if (p.projectId == projectId) p]
      ..sort((a, b) => b.date.compareTo(a.date));
    return [for (final p in (limit == null ? list : list.take(limit))) _signed(p)];
  }

  @override
  Future<int> countPhotos(String projectId) async {
    _check();
    return photos.where((p) => p.projectId == projectId).length;
  }

  @override
  Future<Map<String, String>> signUrls(List<String> storagePaths) async {
    _check();
    return {for (final p in storagePaths) p: 'https://fake.test/$p'};
  }

  @override
  Future<ProjectPhoto> uploadPhoto(
    String projectId, {
    required Uint8List bytes,
    required String fileName,
    Uint8List? thumbnailBytes,
    String contentType = 'image/jpeg',
    String photoType = 'progress',
    String? phaseId,
    String? roomTag,
    String? caption,
    DateTime? takenAt,
    String? noteId,
  }) async {
    _check();
    final id = _id('photo');
    final folder = '${_FakeBase.fakeUserId}/${_FakeBase.fakePropertyId}/$projectId';
    final photo = ProjectPhoto(
      id: id,
      projectId: projectId,
      storagePath: '$folder/$id-$fileName',
      thumbnailPath: thumbnailBytes == null ? null : '$folder/thumb_$id-$fileName',
      photoType: photoType,
      phaseId: phaseId,
      roomTag: roomTag,
      caption: caption,
      takenAt: takenAt ?? _now,
      noteId: noteId,
      createdAt: _now,
    );
    photos.add(photo);
    return _signed(photo);
  }

  int _index(String id) {
    final i = photos.indexWhere((p) => p.id == id);
    if (i < 0) throw StateError('No photo $id');
    return i;
  }

  @override
  Future<ProjectPhoto> updatePhoto(
    String photoId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _index(photoId);
    return photos[i] = _patch(photos[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id', 'storage_path', 'thumbnail_path'}
            .contains(e.key))
          e.key: e.value,
    }, ProjectPhoto.fromJson);
  }

  @override
  Future<DeletedPhoto> deletePhoto(ProjectPhoto photo) async {
    _check();
    final deleted = DeletedPhoto(
      photo: photo,
      sortOrder: 3,
      pairs: [
        for (final p in pairs)
          if (p.beforePhotoId == photo.id || p.afterPhotoId == photo.id) p,
      ],
    );
    photos.removeWhere((p) => p.id == photo.id);
    pairs.removeWhere((p) => p.beforePhotoId == photo.id);
    for (var i = 0; i < pairs.length; i++) {
      if (pairs[i].afterPhotoId == photo.id) {
        pairs[i] = PhotoPair.fromJson({
          ...pairs[i].toJson(),
          'after_photo_id': null,
        });
      }
    }
    return deleted;
  }

  /// `sort_order` of the last restored photo.
  int? restoredSortOrder;

  @override
  Future<ProjectPhoto> restorePhoto(DeletedPhoto deleted) async {
    _check();
    final photo = deleted.photo;
    photos.add(photo);
    restoredSortOrder = deleted.sortOrder;
    for (final pair in deleted.pairs) {
      final i = pairs.indexWhere((p) => p.id == pair.id);
      if (i < 0) {
        pairs.add(pair);
      } else {
        pairs[i] = pairs[i].copyWith(afterPhotoId: photo.id);
      }
    }
    return _signed(photo);
  }

  @override
  Future<void> purgePhotoFiles(ProjectPhoto photo) async {
    purged.addAll([photo.storagePath, ?photo.thumbnailPath]);
  }

  @override
  Future<Map<String, List<ProjectPhoto>>> photosByNote(String projectId) async {
    _check();
    final byNote = <String, List<ProjectPhoto>>{};
    for (final p in photos) {
      if (p.projectId == projectId && p.noteId != null) {
        byNote.putIfAbsent(p.noteId!, () => []).add(_signed(p));
      }
    }
    return byNote;
  }

  @override
  Future<List<PhotoPair>> listPairs(String projectId) async {
    _check();
    return [for (final p in pairs) if (p.projectId == projectId) p]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void _tag(String photoId, String type) {
    final i = photos.indexWhere((p) => p.id == photoId);
    if (i >= 0) photos[i] = photos[i].copyWith(photoType: type);
  }

  @override
  Future<PhotoPair> createPair(
    String projectId, {
    required String beforePhotoId,
    String? afterPhotoId,
    String? name,
  }) async {
    _check();
    final now = _now;
    final pair = PhotoPair(
      id: _id('pair'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      beforePhotoId: beforePhotoId,
      afterPhotoId: afterPhotoId,
      name: name,
      createdAt: now,
      updatedAt: now,
    );
    pairs.add(pair);
    _tag(beforePhotoId, 'before');
    if (afterPhotoId != null) _tag(afterPhotoId, 'after');
    return pair;
  }

  @override
  Future<PhotoPair> updatePair(String pairId, Map<String, dynamic> data) async {
    _check();
    final i = pairs.indexWhere((p) => p.id == pairId);
    if (i < 0) throw StateError('No pair $pairId');
    final clean = {
      for (final e in data.entries)
        if (const {'name', 'before_photo_id', 'after_photo_id'}.contains(e.key))
          e.key: e.value,
      'updated_at': _now,
    };
    final pair = pairs[i] = _patch(pairs[i].toJson(), clean, PhotoPair.fromJson);
    if (data.containsKey('before_photo_id')) _tag(pair.beforePhotoId, 'before');
    if (data.containsKey('after_photo_id') && pair.afterPhotoId != null) {
      _tag(pair.afterPhotoId!, 'after');
    }
    return pair;
  }

  @override
  Future<void> deletePair(String pairId) async {
    _check();
    pairs.removeWhere((p) => p.id == pairId);
  }

  @override
  Future<PhotoPair> restorePair(PhotoPair pair) async {
    _check();
    pairs.add(pair);
    return pair;
  }
}

// ── Notes ───────────────────────────────────────────────────────────────────

class FakeProjectNotesRepository extends _FakeBase
    implements ProjectNotesRepository {
  FakeProjectNotesRepository({List<ProjectJournalNote>? notes})
      : notes = notes ?? [];

  /// Includes soft-deleted rows.
  final List<ProjectJournalNote> notes;

  @override
  Future<List<ProjectJournalNote>> listNotes(String projectId) async {
    _check();
    return [
      for (final n in notes)
        if (n.projectId == projectId && n.deletedAt == null) n,
    ]..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        final c = b.noteDate.compareTo(a.noteDate);
        return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      });
  }

  @override
  Future<ProjectJournalNote> addNote(
    String projectId, {
    required String content,
    String? title,
    String noteKind = 'note',
    DateTime? noteDate,
    String? phaseId,
    String? contactId,
    String? documentId,
    bool isPinned = false,
  }) async {
    _check();
    final now = _now;
    final note = ProjectJournalNote(
      id: _id('note'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      title: title,
      content: content,
      noteKind: noteKind,
      noteDate: noteDate ?? ProjectPlanService.dateOnly(now),
      phaseId: phaseId,
      contactId: contactId,
      documentId: documentId,
      isPinned: isPinned,
      createdAt: now,
      updatedAt: now,
    );
    notes.add(note);
    return note;
  }

  int _index(String id) {
    final i = notes.indexWhere((n) => n.id == id);
    if (i < 0) throw StateError('No note $id');
    return i;
  }

  @override
  Future<ProjectJournalNote> updateNote(
    String noteId,
    Map<String, dynamic> data,
  ) async {
    _check();
    final i = _index(noteId);
    return notes[i] = _patch(notes[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id'}.contains(e.key)) e.key: e.value,
      'updated_at': _now,
    }, ProjectJournalNote.fromJson);
  }

  @override
  Future<ProjectJournalNote> setPinned(String noteId, bool pinned) =>
      updateNote(noteId, {'is_pinned': pinned});

  @override
  Future<ProjectJournalNote> setFollowUpDone(String noteId, bool done) =>
      updateNote(noteId, {'follow_up_done_at': done ? _now : null});

  @override
  Future<void> softDeleteNote(String noteId) async {
    _check();
    final i = _index(noteId);
    notes[i] = notes[i].copyWith(deletedAt: _now);
  }

  @override
  Future<ProjectJournalNote> restoreNote(String noteId) async {
    _check();
    final i = _index(noteId);
    return notes[i] = ProjectJournalNote.fromJson({
      ...notes[i].toJson(),
      'deleted_at': null,
    });
  }
}

// ── Documents ───────────────────────────────────────────────────────────────

class FakeProjectDocumentsRepository extends _FakeBase
    implements ProjectDocumentsRepository {
  FakeProjectDocumentsRepository({
    List<ProjectDocumentLink>? links,
    List<ProjectDocumentCandidate>? documents,
    List<MissingPaperwork>? missing,
  })  : links = links ?? [],
        documents = documents ?? [],
        missing = missing ?? [];

  final List<ProjectDocumentLink> links;

  /// The property's documents offered by [candidateDocuments] (their
  /// `linkedAs` is recomputed from [links]).
  final List<ProjectDocumentCandidate> documents;

  /// Returned as is by [missingPaperwork].
  final List<MissingPaperwork> missing;

  @override
  Future<List<ProjectDocumentLink>> listLinks(String projectId) async {
    _check();
    return [for (final l in links) if (l.projectId == projectId) l]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  ProjectDocumentLink _link(
    String projectId,
    String documentId,
    String linkType,
    String? contactId,
  ) {
    if (links.any((l) => l.projectId == projectId && l.documentId == documentId)) {
      throw Exception('Document is already linked');
    }
    final doc = documents.where((d) => d.id == documentId).firstOrNull;
    final link = ProjectDocumentLink(
      id: _id('link'),
      projectId: projectId,
      documentId: documentId,
      linkType: linkType,
      linkedBy: _FakeBase.fakeUserId,
      createdAt: _now,
      contactId: contactId,
      documentName: doc?.name ?? 'Document',
      documentTypeName: doc?.typeName,
      documentCreatedAt: doc?.createdAt,
    );
    links.add(link);
    return link;
  }

  @override
  Future<ProjectDocumentLink> linkDocument(
    String projectId,
    String documentId, {
    String linkType = 'general',
    String? contactId,
  }) async {
    _check();
    return _link(projectId, documentId, linkType, contactId);
  }

  @override
  Future<List<ProjectDocumentLink>> linkDocuments(
    String projectId,
    List<({String documentId, String linkType})> documents,
  ) async {
    _check();
    return [
      for (final d in documents) _link(projectId, d.documentId, d.linkType, null),
    ];
  }

  @override
  Future<ProjectDocumentLink> updateLinkType(
    String linkId,
    String linkType,
  ) async {
    _check();
    final i = links.indexWhere((l) => l.id == linkId);
    return links[i] = links[i].copyWith(linkType: linkType);
  }

  @override
  Future<void> unlink(String linkId) async {
    _check();
    links.removeWhere((l) => l.id == linkId);
  }

  @override
  Future<ProjectDocumentLink> restoreLink(ProjectDocumentLink link) async {
    _check();
    links.add(link);
    return link;
  }

  @override
  Future<List<ProjectDocumentCandidate>> candidateDocuments(
    String projectId, {
    String? search,
    String? linkType,
  }) async {
    _check();
    final q = search?.trim().toLowerCase() ?? '';
    return [
      for (final d in documents)
        if ((q.isEmpty || d.name.toLowerCase().contains(q)) &&
            (linkType == null || d.suggestedLinkType == linkType))
          ProjectDocumentCandidate(
            id: d.id,
            name: d.name,
            typeName: d.typeName,
            createdAt: d.createdAt,
            linkedAs: links
                .where((l) => l.projectId == projectId && l.documentId == d.id)
                .map((l) => l.linkType)
                .firstOrNull,
          ),
    ];
  }

  @override
  Future<List<MissingPaperwork>> missingPaperwork(String projectId) async {
    _check();
    return List.of(missing);
  }
}

// ── Steps ───────────────────────────────────────────────────────────────────

class FakeProjectStepsRepository extends _FakeBase
    implements ProjectStepsRepository {
  FakeProjectStepsRepository({List<ProjectStep>? steps}) : steps = steps ?? [];

  final List<ProjectStep> steps;

  @override
  Future<List<ProjectStep>> listSteps(
    String projectId, {
    bool includeDone = false,
  }) async {
    _check();
    return [
      for (final s in steps)
        if (s.projectId == projectId && (includeDone || !s.isDone)) s,
    ];
  }

  @override
  Future<List<ProjectStep>> openStepsForProperty({DateTime? today}) async {
    _check();
    final day = ProjectPlanService.dateOnly(today ?? _now);
    return [
      for (final s in steps)
        if (!s.isDone &&
            (s.snoozedUntil == null ||
                !ProjectPlanService.dateOnly(s.snoozedUntil!).isAfter(day)))
          s,
    ];
  }

  @override
  Future<ProjectStep> addStep(
    String projectId, {
    required String title,
    String kind = 'todo',
    String? phaseId,
    DateTime? dueDate,
    String? contactId,
  }) async {
    _check();
    final now = _now;
    final step = ProjectStep(
      id: _id('step'),
      projectId: projectId,
      userId: _FakeBase.fakeUserId,
      title: title,
      kind: kind,
      phaseId: phaseId,
      dueDate: dueDate,
      contactId: contactId,
      createdAt: now,
      updatedAt: now,
    );
    steps.add(step);
    return step;
  }

  int _index(String id) {
    final i = steps.indexWhere((s) => s.id == id);
    if (i < 0) throw StateError('No step $id');
    return i;
  }

  @override
  Future<ProjectStep> updateStep(String stepId, Map<String, dynamic> data) async {
    _check();
    final i = _index(stepId);
    return steps[i] = _patch(steps[i].toJson(), {
      for (final e in data.entries)
        if (!const {'id', 'user_id', 'project_id'}.contains(e.key)) e.key: e.value,
      'updated_at': _now,
    }, ProjectStep.fromJson);
  }

  @override
  Future<ProjectStep> setDone(String stepId, bool done) =>
      updateStep(stepId, {'done_at': done ? _now : null});

  @override
  Future<ProjectStep> snooze(String stepId, DateTime until) =>
      updateStep(stepId, {'snoozed_until': ProjectPlanService.dateOnly(until)});

  @override
  Future<void> deleteStep(String stepId) async {
    _check();
    steps.removeWhere((s) => s.id == stepId);
  }

  @override
  Future<ProjectStep> restoreStep(ProjectStep step) async {
    _check();
    steps.add(step);
    return step;
  }
}
