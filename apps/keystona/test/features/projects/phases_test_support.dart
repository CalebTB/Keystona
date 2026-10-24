import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/fake_projects_repositories.dart';
import '../../support/responsive_harness.dart';

const kProjectId = 'project-1';
final _now = DateTime(2026, 10, 5);

Project kProject() => Project(
      id: kProjectId,
      propertyId: 'property-1',
      userId: 'user-1',
      name: 'Primary bath renovation',
      projectType: 'bathroom_remodel',
      status: 'in_progress',
      estimatedBudget: 14500,
      createdAt: _now,
      updatedAt: _now,
    );

ProjectPhase kPhase(
  String id,
  String name,
  int order, {
  String status = 'planning',
  DateTime? start,
  DateTime? end,
  double? budget,
  String? description,
}) =>
    ProjectPhase(
      id: id,
      projectId: kProjectId,
      userId: 'user-1',
      name: name,
      description: description,
      status: status,
      sortOrder: order,
      plannedStartDate: start,
      plannedEndDate: end,
      plannedBudget: budget,
      createdAt: _now,
      updatedAt: _now,
    );

/// The kit's five phases.
List<ProjectPhase> kPhases() => [
      kPhase('demo', 'Demo & prep', 1,
          status: 'completed',
          start: DateTime(2026, 8, 31),
          end: DateTime(2026, 9, 5),
          budget: 1200),
      kPhase('plumb', 'Plumbing rough-in', 2,
          status: 'completed',
          start: DateTime(2026, 9, 8),
          end: DateTime(2026, 9, 19),
          budget: 2800),
      kPhase('tile', 'Tile & fixtures', 3,
          status: 'in_progress',
          start: DateTime(2026, 9, 28),
          end: DateTime(2026, 10, 23),
          budget: 6000,
          description: 'Tiler on site Mon–Thu.'),
      kPhase('paint', 'Paint & trim', 4,
          start: DateTime(2026, 10, 26),
          end: DateTime(2026, 11, 2),
          budget: 600),
      kPhase('final', 'Final walkthrough', 5,
          start: DateTime(2026, 11, 6), end: DateTime(2026, 11, 6), budget: 2400),
    ];

ProjectBudgetItem kSpend(String phaseId, double amount) => ProjectBudgetItem(
      id: 'item-$phaseId',
      projectId: kProjectId,
      userId: 'user-1',
      name: 'Tile',
      category: 'materials',
      actualCost: amount,
      phaseId: phaseId,
      createdAt: _now,
      updatedAt: _now,
    );

class PhasesHarness {
  PhasesHarness({List<ProjectPhase>? phases, this.online = true})
      : phasesRepo = FakeProjectPhasesRepository(phases: phases ?? kPhases()),
        projectsRepo = FakeProjectsRepository(projects: [kProject()]),
        budgetRepo = FakeProjectBudgetRepository(
          items: [kSpend('tile', 4580)],
          totals: {kProjectId: 14500},
        );

  final FakeProjectPhasesRepository phasesRepo;
  final FakeProjectsRepository projectsRepo;
  final FakeProjectBudgetRepository budgetRepo;
  final bool online;

  List<Override> get overrides => [
        projectPhasesRepositoryProvider.overrideWithValue(phasesRepo),
        projectsRepositoryProvider.overrideWithValue(projectsRepo),
        projectBudgetRepositoryProvider.overrideWithValue(budgetRepo),
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
      ];
}

/// Pumps [initial] (the screen under test) inside a GoRouter so `context.pop`
/// / `context.push` work, under the harness's providers, viewport and scale.
/// The router starts at `/` (a plain "home" page) and pushes [initial] on top,
/// so a pop is visible as "home" coming back.
Future<GoRouter> pumpRouted(
  WidgetTester tester,
  PhasesHarness harness,
  Widget initial, {
  TestViewport? viewport,
  double textScale = 1.0,
  List<RouteBase> extraRoutes = const [],
}) async {
  final size = (viewport ?? kViewports[1]).size;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
      GoRoute(path: '/screen', builder: (_, _) => initial),
      ...extraRoutes,
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: harness.overrides,
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
      ),
    ),
  );
  unawaited(router.push('/screen'));
  await tester.pumpAndSettle();
  return router;
}
