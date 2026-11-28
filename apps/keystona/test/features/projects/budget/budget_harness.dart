import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/features/projects/models/budget_category.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/models/project_trip.dart';
import 'package:keystona/features/projects/providers/budget_receipt_uploader.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';
import 'package:keystona/features/projects/services/project_budget_service.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';

const String kProjectId = 'project-1';
final DateTime kToday = DateTime(2026, 10, 5);
final DateTime _created = DateTime(2026, 8, 1);

Project testProject({
  double? budget = 14500,
  String status = 'in_progress',
  String name = 'Bath renovation',
}) =>
    Project(
      id: kProjectId,
      propertyId: 'property-1',
      userId: 'user-1',
      name: name,
      projectType: 'bathroom_remodel',
      status: status,
      estimatedBudget: budget,
      createdAt: _created,
      updatedAt: _created,
    );

BudgetCategory testCategory(String category, double planned) => BudgetCategory(
      id: 'cat-$category',
      projectId: kProjectId,
      userId: 'user-1',
      category: category,
      plannedAmount: planned,
      createdAt: _created,
      updatedAt: _created,
    );

int _seq = 0;

/// A budget line. [on] is the purchase day; amounts are positive (a return
/// is stored negative).
ProjectBudgetItem testItem(
  String name,
  String category,
  double amount, {
  DateTime? on,
  bool paid = true,
  String? vendor,
  double? quantity,
  double? unitPrice,
  String? unit,
  bool isReturn = false,
  bool isFee = false,
  String? tripId,
  String? phaseId,
  String? receiptDocumentId,
}) {
  _seq++;
  return ProjectBudgetItem(
    // Not `item-N`: the fake repository mints those, and a shared id made an
    // added expense replace the seeded line with the same number.
    id: 'seed-item-$_seq',
    projectId: kProjectId,
    userId: 'user-1',
    name: name,
    category: category,
    actualCost: isReturn ? -amount : amount,
    isPaid: paid,
    vendor: vendor,
    purchasedOn: on ?? kToday,
    quantity: quantity,
    unit: unit,
    unitPrice: unitPrice,
    isReturn: isReturn,
    isFee: isFee,
    itemKey: ProjectBudgetService.itemKeyFor(name),
    tripId: tripId,
    phaseId: phaseId,
    receiptDocumentId: receiptDocumentId,
    createdAt: DateTime(2026, 8, 1, 0, 0, _seq),
    updatedAt: _created,
  );
}

ProjectTrip testTrip(String id, String vendor, DateTime on, {String? receipt}) =>
    ProjectTrip(
      id: id,
      projectId: kProjectId,
      userId: 'user-1',
      vendor: vendor,
      purchasedOn: on,
      receiptDocumentId: receipt,
      createdAt: _created,
      updatedAt: _created,
    );

ProjectPhase testPhase(
  String id,
  String name,
  DateTime start,
  DateTime end,
  double budget, {
  int order = 0,
  String status = 'planning',
}) =>
    ProjectPhase(
      id: id,
      projectId: kProjectId,
      userId: 'user-1',
      name: name,
      status: status,
      sortOrder: order,
      plannedStartDate: start,
      plannedEndDate: end,
      plannedBudget: budget,
      createdAt: _created,
      updatedAt: _created,
    );

/// The Bath renovation of the kit (BudgetTimeline): $8,420 of $14,500, with
/// Fixtures $620 over and $1,500 set aside in Contingency.
FakeProjectBudgetRepository bathBudget() => FakeProjectBudgetRepository(
      totals: {kProjectId: 14500},
      categories: [
        testCategory('labor', 7000),
        testCategory('materials', 4500),
        testCategory('fixtures', 1000),
        testCategory('permits', 500),
        testCategory('contingency', 1500),
      ],
      items: [
        testItem('Demo crew', 'labor', 1200, on: DateTime(2026, 8, 31)),
        testItem('Plumbing rough-in', 'labor', 1600, on: DateTime(2026, 9, 19)),
        testItem('Tiler deposit', 'labor', 1400, on: DateTime(2026, 9, 28)),
        testItem('PEX & fittings', 'materials', 250, on: DateTime(2026, 9, 8)),
        testItem('Backer board', 'materials', 330, on: DateTime(2026, 9, 22)),
        testItem('Floor tile', 'materials', 860, on: DateTime(2026, 9, 24)),
        testItem('Shower wall tile', 'materials', 640, on: DateTime(2026, 9, 24)),
        testItem('Grout & sealant', 'materials', 100,
            on: DateTime(2026, 10, 4), paid: false),
        testItem('36" vanity', 'fixtures', 890,
            on: DateTime(2026, 10, 1), vendor: 'Brightway Home'),
        testItem('Toilet', 'fixtures', 310,
            on: DateTime(2026, 10, 1), vendor: 'Brightway Home'),
        testItem('Shower trim kit', 'fixtures', 420,
            on: DateTime(2026, 10, 3), vendor: 'Ace Supply', paid: false),
        testItem('Building permit', 'permits', 300, on: DateTime(2026, 8, 28)),
        testItem('Plumbing permit', 'permits', 120, on: DateTime(2026, 9, 2)),
      ],
    );

List<ProjectPhase> bathPhases() => [
      testPhase('ph-1', 'Demo', DateTime(2026, 8, 31), DateTime(2026, 9, 5), 1200,
          status: 'completed'),
      testPhase('ph-2', 'Tile & fixtures', DateTime(2026, 9, 28),
          DateTime(2026, 10, 23), 6000,
          order: 1, status: 'in_progress'),
    ];

/// A receipt-mode category: quantity lines over two Valley Lumber trips.
FakeProjectBudgetRepository materialsBudget() {
  final jun14 = DateTime(2026, 6, 14);
  final jun21 = DateTime(2026, 6, 21);
  return FakeProjectBudgetRepository(
    totals: {kProjectId: 18000},
    categories: [testCategory('materials', 6500), testCategory('contingency', 1200)],
    trips: [
      testTrip('t1', 'Valley Lumber', jun14, receipt: 'doc-1'),
      testTrip('t2', 'Valley Lumber', jun21),
    ],
    items: [
      testItem('2×4×8′ stud', 'materials', 428,
          on: jun14, vendor: 'Valley Lumber', quantity: 100, unitPrice: 4.28,
          unit: 'each', tripId: 't1'),
      testItem('Drywall screws, 5 lb', 'materials', 79.44,
          on: jun14, vendor: 'Valley Lumber', quantity: 3, unitPrice: 26.48,
          unit: 'each', tripId: 't1'),
      testItem('2×4×8′ stud', 'materials', 128.4,
          on: jun21, vendor: 'Valley Lumber', quantity: 30, unitPrice: 4.28,
          unit: 'each', tripId: 't2'),
      testItem('2×4×8′ stud', 'materials', 25.68,
          on: jun21, vendor: 'Valley Lumber', quantity: 6, unitPrice: 4.28,
          unit: 'each', tripId: 't2', isReturn: true),
      testItem('Delivery', 'materials', 79,
          on: jun21, vendor: 'Valley Lumber', quantity: 1, unitPrice: 79,
          isFee: true, tripId: 't2'),
    ],
  );
}

/// Stands in for the Docs upload.
class FakeReceiptUploader implements BudgetReceiptUploader {
  final uploaded = <String>[];
  Object? failWith;

  @override
  Future<String> upload(File file, {required String name}) async {
    final error = failWith;
    if (error != null) throw error;
    uploaded.add(name);
    return 'doc-${uploaded.length}';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Overrides the repositories the budget screens read.
Widget Function(Widget) budgetScope({
  FakeProjectBudgetRepository? budget,
  Project? project,
  List<ProjectPhase>? phases,
  bool online = true,
  FakeReceiptUploader? uploader,
}) =>
    (child) => ProviderScope(
          retry: noAutomaticRetry,
          overrides: [
            projectBudgetRepositoryProvider
                .overrideWithValue(budget ?? bathBudget()),
            projectsRepositoryProvider.overrideWithValue(
              FakeProjectsRepository(projects: [project ?? testProject()]),
            ),
            projectPhasesRepositoryProvider.overrideWithValue(
              FakeProjectPhasesRepository(phases: phases ?? bathPhases()),
            ),
            isOnlineProvider.overrideWith((ref) => Stream.value(online)),
            budgetReceiptUploaderProvider
                .overrideWithValue(uploader ?? FakeReceiptUploader()),
          ],
          child: child,
        );

/// Like `testResponsive`, but waits for the data first (the skeleton shimmer
/// never settles, so these screens must be loaded before the check).
void testBudgetResponsive(
  String description,
  Widget Function() build, {
  required Widget Function(Widget) wrap,
}) {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('$description @ ${viewport.name}, text x$scale',
          (tester) async {
        await pumpScreen(
          tester,
          build,
          viewport: viewport,
          textScale: scale,
          wrap: wrap,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

/// A budget repository whose line fetch waits for [gate] (holds the skeleton).
class SlowBudgetRepository extends FakeProjectBudgetRepository {
  SlowBudgetRepository() : super(totals: {kProjectId: 14500});

  final gate = Completer<void>();

  @override
  Future<List<ProjectBudgetItem>> items(String projectId, {String? category}) async {
    await gate.future;
    return super.items(projectId, category: category);
  }
}
