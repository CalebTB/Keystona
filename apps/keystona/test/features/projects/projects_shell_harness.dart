import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_overview.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/models/project_step.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_contractors_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_documents_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_notes_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_photos_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_steps_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/fake_projects_repositories.dart';
import '../../support/responsive_harness.dart';

/// The day the shell tests treat as "today".
DateTime today() => DateTime.now();

DateTime daysFromNow(int days) {
  final t = today();
  return DateTime(t.year, t.month, t.day + days);
}

Project project(
  String id, {
  String name = 'Primary bath renovation',
  String status = 'in_progress',
  String workType = 'mixed',
  double? budget = 14500,
  double spent = 8420,
  DateTime? plannedStart,
  DateTime? plannedEnd,
  DateTime? actualStart,
  DateTime? actualEnd,
  String? nextTime,
}) =>
    Project(
      id: id,
      propertyId: 'property-1',
      userId: 'user-1',
      name: name,
      projectType: 'bathroom_remodel',
      projectKind: 'renovation',
      status: status,
      workType: workType,
      estimatedBudget: budget,
      actualSpent: spent,
      plannedStartDate: plannedStart,
      plannedEndDate: plannedEnd,
      actualStartDate: actualStart,
      actualEndDate: actualEnd,
      nextTimeNotes: nextTime,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 6, 1),
    );

ProjectPhase phase(
  String id,
  String projectId,
  String name,
  int order, {
  String status = 'planning',
  DateTime? start,
  DateTime? end,
}) =>
    ProjectPhase(
      id: id,
      projectId: projectId,
      userId: 'user-1',
      name: name,
      status: status,
      sortOrder: order,
      plannedStartDate: start,
      plannedEndDate: end,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

ProjectStep step(
  String id,
  String projectId, {
  String title = 'Choose grout color',
  String kind = 'decision',
  DateTime? due,
}) =>
    ProjectStep(
      id: id,
      projectId: projectId,
      userId: 'user-1',
      title: title,
      kind: kind,
      dueDate: due,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

/// Every projects fake a screen may read.
class ProjectsTestRepos {
  ProjectsTestRepos({
    FakeProjectsRepository? projects,
    FakeProjectPhasesRepository? phases,
    FakeProjectStepsRepository? steps,
  })  : projects = projects ?? FakeProjectsRepository(),
        phases = phases ?? FakeProjectPhasesRepository(),
        steps = steps ?? FakeProjectStepsRepository();

  final FakeProjectsRepository projects;
  final FakeProjectPhasesRepository phases;
  final FakeProjectStepsRepository steps;
  final budget = FakeProjectBudgetRepository();
  final contractors = FakeProjectContractorsRepository();
  final photos = FakeProjectPhotosRepository();
  final notes = FakeProjectNotesRepository();
  final documents = FakeProjectDocumentsRepository();

  /// Seeds a project and its phases in both fakes.
  void seed(Project p, [List<ProjectPhase> list = const []]) {
    projects.projects.add(p);
    projects.phases[p.id] = list;
    phases.phases.addAll(list);
  }
}

Widget Function(Widget) projectsScope(
  ProjectsTestRepos repos, {
  bool online = true,
  bool premium = false,
  List<Override> extraOverrides = const [],
}) =>
    (child) => ProviderScope(
          retry: noAutomaticRetry,
          overrides: [
            projectsRepositoryProvider.overrideWithValue(repos.projects),
            projectPhasesRepositoryProvider.overrideWithValue(repos.phases),
            projectStepsRepositoryProvider.overrideWithValue(repos.steps),
            projectBudgetRepositoryProvider.overrideWithValue(repos.budget),
            projectContractorsRepositoryProvider
                .overrideWithValue(repos.contractors),
            projectPhotosRepositoryProvider.overrideWithValue(repos.photos),
            projectNotesRepositoryProvider.overrideWithValue(repos.notes),
            projectDocumentsRepositoryProvider
                .overrideWithValue(repos.documents),
            isOnlineProvider.overrideWith((ref) => Stream.value(online)),
            isPremiumProvider.overrideWithValue(premium),
            ...extraOverrides,
          ],
          child: child,
        );

/// A projects repository whose overview load waits for [gate] (holds the
/// skeleton on screen).
class SlowProjectsRepository extends FakeProjectsRepository {
  final gate = Completer<void>();

  @override
  Future<List<ProjectOverview>> listOverviews() async {
    await gate.future;
    return super.listOverviews();
  }

  @override
  Future<Project?> getProject(String projectId) async {
    await gate.future;
    return super.getProject(projectId);
  }
}

/// [testResponsive] that waits for the providers to load before looking for
/// layout errors.
void testShellResponsive(
  String description,
  Widget Function() build, {
  required Widget Function(Widget) wrap,
}) {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('$description @ ${viewport.name}, text x$scale', (tester) async {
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

/// Five in-progress / planning / done projects for a busy Projects tab.
ProjectsTestRepos busyRepos() {
  final repos = ProjectsTestRepos();
  repos.seed(
    project(
      'fence',
      name: 'Fence replacement',
      workType: 'contractor',
      budget: 5400,
      spent: 1100,
      plannedEnd: daysFromNow(20),
    ),
    [
      phase('f1', 'fence', 'Order materials', 1,
          start: daysFromNow(-12), end: daysFromNow(-9)),
      phase('f2', 'fence', 'Build', 2,
          start: daysFromNow(-8), end: daysFromNow(10)),
    ],
  );
  repos.seed(
    project('kitchen',
        name: 'Kitchen backsplash',
        workType: 'diy',
        budget: 2000,
        spent: 1840,
        plannedEnd: daysFromNow(5)),
    [
      phase('k1', 'kitchen', 'Prep', 1,
          status: 'completed', start: daysFromNow(-10), end: daysFromNow(-8)),
      phase('k2', 'kitchen', 'Tile', 2,
          status: 'in_progress', start: daysFromNow(-7), end: daysFromNow(4)),
    ],
  );
  repos.seed(project('deck', name: 'Backyard deck', status: 'planning'));
  repos.seed(project('hold', name: 'Basement finishing', status: 'on_hold'));
  repos.seed(
    project('done', name: 'Guest bath refresh', status: 'completed',
        actualStart: DateTime(2026, 4, 20), actualEnd: DateTime(2026, 5, 24)),
  );
  return repos;
}
