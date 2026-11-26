import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/projects/widgets/project_next_step_row.dart';
import 'package:keystona/features/projects/screens/project_detail_screen.dart';
import 'package:keystona/features/projects/widgets/project_detail_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/responsive_harness.dart';
import 'projects_shell_harness.dart';

const _marker = 'projects list route';

ProjectsTestRepos _repos({bool allDone = false, bool withStep = false}) {
  final repos = ProjectsTestRepos();
  repos.seed(
    project('bath', actualStart: daysFromNow(-30), plannedEnd: daysFromNow(20)),
    [
      phase(
        'p1',
        'bath',
        'Demo & prep',
        1,
        status: 'completed',
        start: daysFromNow(-30),
        end: daysFromNow(-25),
      ),
      phase(
        'p2',
        'bath',
        'Plumbing rough-in',
        2,
        status: 'completed',
        start: daysFromNow(-24),
        end: daysFromNow(-15),
      ),
      phase(
        'p3',
        'bath',
        'Tile & fixtures',
        3,
        status: allDone ? 'completed' : 'in_progress',
        start: daysFromNow(-14),
        end: daysFromNow(5),
      ),
      phase(
        'p4',
        'bath',
        'Paint & trim',
        4,
        status: allDone ? 'completed' : 'planning',
        start: daysFromNow(6),
        end: daysFromNow(12),
      ),
    ],
  );
  if (withStep) {
    repos.steps.steps.add(step('s1', 'bath', due: daysFromNow(12)));
  }
  return repos;
}

Future<void> _open(
  WidgetTester tester,
  ProjectsTestRepos repos, {
  String id = 'bath',
  bool online = true,
}) async {
  await pumpScreen(
    tester,
    () => ProjectDetailScreen(projectId: id),
    viewport: kViewports[1],
    wrap: projectsScope(repos, online: online),
  );
  await tester.pumpAndSettle();
}

Future<void> _openInRouter(WidgetTester tester, ProjectsTestRepos repos) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const ProjectDetailScreen(projectId: 'bath'),
      ),
      GoRoute(
        path: AppRoutes.projects,
        builder: (_, _) => const Scaffold(body: Text(_marker)),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    projectsScope(repos)(MaterialApp.router(routerConfig: router)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'pull to refresh is the arch and reloads the project',
    (t) async {
      final repos = _repos();
      await _open(t, repos);
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(RefreshIndicator), findsNothing);
      final list = repos.projects.projects;
      list[list.indexWhere((p) => p.id == 'bath')] = list
          .firstWhere((p) => p.id == 'bath')
          .copyWith(name: 'Renamed bath');
      expect(find.text('Renamed bath'), findsNothing);
      await t.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Renamed bath'), findsWidgets);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testShellResponsive(
    'project detail',
    () => const ProjectDetailScreen(projectId: 'bath'),
    wrap: projectsScope(_repos(withStep: true)),
  );

  testWidgets('header, summary and the phase line', (t) async {
    await _open(t, _repos());
    expect(find.text('Primary bath renovation'), findsOneWidget);
    expect(find.textContaining('IN PROGRESS · STARTED'), findsOneWidget);
    expect(find.text('Phase 3 of 4 · Tile & fixtures'), findsOneWidget);
    expect(find.textContaining('ENDS'), findsOneWidget);
    expect(find.text('Phases · 4'), findsOneWidget);
  });

  testWidgets('back is at the left edge, Edit at the right edge', (t) async {
    await _open(t, _repos());
    final back = t.getTopLeft(find.text(ProjectsCopy.backToProjects));
    final edit = t.getTopRight(find.text(ProjectsCopy.edit));
    expect(back.dx, lessThan(kViewports[1].size.width * 0.25));
    expect(edit.dx, greaterThan(kViewports[1].size.width * 0.85));
  });

  testWidgets('the project\'s next step can be ticked off', (t) async {
    final semantics = t.ensureSemantics();
    final repos = _repos(withStep: true);
    await _open(t, repos);
    expect(find.text('Choose grout color'), findsOneWidget);
    expect(find.text('12 DAYS'), findsOneWidget);
    await t.tap(
      find.bySemanticsLabel(ProjectsCopy.markDone('Choose grout color')),
    );
    await t.pumpAndSettle();
    expect(repos.steps.steps.single.isDone, isTrue);
    // Completed phases carry a DONE pill too: look inside the step row.
    expect(
      find.descendant(
        of: find.byType(ProjectNextStepRow),
        matching: find.text(ProjectsCopy.stepDone),
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(repos.steps.steps.single.isDone, isFalse);
    semantics.dispose();
  });

  testWidgets('skeleton while loading', (t) async {
    final slow = SlowProjectsRepository();
    final repos = ProjectsTestRepos(projects: slow)..seed(project('bath'));
    await pumpScreen(
      t,
      () => const ProjectDetailScreen(projectId: 'bath'),
      viewport: kViewports[1],
      wrap: projectsScope(repos),
    );
    expect(find.byType(ProjectDetailSkeleton), findsOneWidget);
    // C10: the skeleton hands over to the content through the switcher.
    expect(find.byType(AuroraSkeletonSwitcher), findsOneWidget);
    slow.gate.complete();
    await t.pumpAndSettle();
    expect(find.byType(ProjectDetailSkeleton), findsNothing);
  });

  testWidgets('a missing project shows not found', (t) async {
    await _open(t, _repos(), id: 'nope');
    expect(find.text(ProjectsCopy.notFoundTitle), findsOneWidget);
  });

  testWidgets('a load failure shows retry', (t) async {
    final repos = _repos();
    repos.projects.failWith = Exception('boom');
    await _open(t, repos);
    expect(find.text('Try again'), findsOneWidget);
  });

  group('finishing', () {
    testWidgets('offers it when the last phase is done, then Undo reopens', (
      t,
    ) async {
      final repos = _repos(allDone: true);
      await _open(t, repos);
      expect(find.text(ProjectsCopy.finishTitle), findsOneWidget);
      expect(find.text(ProjectsCopy.finishAllDone), findsOneWidget);
      await t.tap(find.text(ProjectsCopy.finishConfirm));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.status, 'completed');
      expect(repos.projects.projects.single.actualEndDate, isNotNull);
      expect(find.text(ProjectsCopy.finishedSnack), findsOneWidget);
      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.status, 'in_progress');
      expect(repos.projects.projects.single.actualEndDate, isNull);
    });

    testWidgets('"Not yet" leaves the project alone', (t) async {
      final repos = _repos(allDone: true);
      await _open(t, repos);
      await t.tap(find.text(ProjectsCopy.finishNotNow));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.status, 'in_progress');
    });

    testWidgets('is not offered while a phase is open', (t) async {
      await _open(t, _repos());
      expect(find.text(ProjectsCopy.finishTitle), findsNothing);
    });

    testWidgets('from the Edit menu', (t) async {
      final repos = _repos();
      await _open(t, repos);
      await t.tap(find.text(ProjectsCopy.edit));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.menuFinish));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.finishConfirm));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.status, 'completed');
    });

    testWidgets('offline: finishing is blocked with a snackbar', (t) async {
      final repos = _repos();
      await _open(t, repos, online: false);
      await t.tap(find.text(ProjectsCopy.edit));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.menuFinish));
      await t.pumpAndSettle();
      expect(find.text(ProjectsCopy.needsConnection), findsOneWidget);
      expect(repos.projects.projects.single.status, 'in_progress');
    });
  });

  group('delete', () {
    testWidgets('confirms, soft deletes, leaves and Undo restores', (t) async {
      final repos = _repos();
      await _openInRouter(t, repos);
      await t.tap(find.text(ProjectsCopy.edit));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.menuDelete));
      await t.pumpAndSettle();
      expect(find.text(ProjectsCopy.deleteTitle), findsOneWidget);
      await t.tap(find.text(ProjectsCopy.deleteConfirm));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.deletedAt, isNotNull);
      expect(find.text(_marker), findsOneWidget);
      expect(find.text(ProjectsCopy.deletedSnack), findsOneWidget);
      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.deletedAt, isNull);
    });

    testWidgets('"Keep it" does nothing', (t) async {
      final repos = _repos();
      await _openInRouter(t, repos);
      await t.tap(find.text(ProjectsCopy.edit));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.menuDelete));
      await t.pumpAndSettle();
      await t.tap(find.text(ProjectsCopy.deleteCancel));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.deletedAt, isNull);
    });
  });
}
