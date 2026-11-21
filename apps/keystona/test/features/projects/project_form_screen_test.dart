import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/projects/screens/project_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/responsive_harness.dart';
import 'projects_shell_harness.dart';

const _detailMarker = 'detail route';
const _listMarker = 'list route';

Future<void> _openInRouter(
  WidgetTester tester,
  ProjectsTestRepos repos,
  Widget form, {
  bool online = true,
}) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(path: '/form', builder: (_, _) => form),
      GoRoute(
        path: AppRoutes.projects,
        builder: (_, _) => const Text(_listMarker),
      ),
      GoRoute(
        path: AppRoutes.projectDetail,
        builder: (_, _) => const Text(_detailMarker),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    projectsScope(repos, online: online)(
      MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester t, String name) async {
  await t.enterText(find.byType(TextField).first, name);
  await t.pump();
}

VoidCallback? _saveAction(WidgetTester t) =>
    t.widget<SaveButton>(find.byType(SaveButton)).onPressed;

/// Horizontal offset of the first [AuroraShake] (non-zero mid-shake, A6).
double _shakeDx(WidgetTester t) => t
    .widget<Transform>(
      find
          .descendant(
            of: find.byType(AuroraShake).first,
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .getTranslation()
    .x;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testShellResponsive(
    'new project form',
    () => const ProjectFormScreen(),
    wrap: projectsScope(ProjectsTestRepos()),
  );

  testWidgets('Save with no name shakes the field and saves nothing', (
    t,
  ) async {
    final repos = ProjectsTestRepos();
    await _openInRouter(t, repos, const ProjectFormScreen());
    expect(find.text(ProjectsCopy.formTitleNew), findsOneWidget);
    expect(_saveAction(t), isNotNull);
    expect(find.text(ProjectsCopy.nameRequired.toUpperCase()), findsNothing);
    t.widget<SaveButton>(find.byType(SaveButton)).onPressed!();
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(_shakeDx(t), isNot(0));
    await t.pumpAndSettle();
    expect(_shakeDx(t), 0);
    expect(find.text(ProjectsCopy.nameRequired.toUpperCase()), findsOneWidget);
    expect(find.text(_listMarker), findsNothing);
    expect(find.text(_detailMarker), findsNothing);
    await _type(t, 'Hall bath refresh');
    expect(
      find.text(ProjectsCopy.nameRequired.toUpperCase()),
      findsNothing,
      reason: 'the error clears once the name is typed',
    );
  });

  testWidgets('Cancel is at the left edge, Save at the right', (t) async {
    await _openInRouter(t, ProjectsTestRepos(), const ProjectFormScreen());
    final cancel = t.getTopLeft(find.text(ProjectsCopy.cancel));
    final save = t.getTopRight(find.byType(SaveButton));
    expect(cancel.dx, lessThan(kViewports[1].size.width * 0.25));
    expect(save.dx, greaterThan(kViewports[1].size.width * 0.85));
  });

  testWidgets('budget and cushion drive the help line and the phase amounts', (
    t,
  ) async {
    await _openInRouter(t, ProjectsTestRepos(), const ProjectFormScreen());
    expect(find.text(ProjectsCopy.roughNumber), findsOneWidget);
    await t.enterText(find.byType(TextField).at(3), '6500');
    await t.pump();
    expect(
      find.text('\$650 SET ASIDE FOR SURPRISES · \$5,850 TO PLAN WITH'),
      findsOneWidget,
    );
    expect(find.text('\$2,340'), findsOneWidget); // Tile & fixtures, 40%
    await t.ensureVisible(find.text('None'));
    await t.pumpAndSettle();
    await t.tap(find.text('None'));
    await t.pump();
    expect(
      find.text('\$0 SET ASIDE FOR SURPRISES · \$6,500 TO PLAN WITH'),
      findsOneWidget,
    );
  });

  testWidgets('the kind changes the phase template', (t) async {
    await _openInRouter(t, ProjectsTestRepos(), const ProjectFormScreen());
    expect(find.text('Demo & prep'), findsOneWidget);
    await t.tap(find.text('Repair'));
    await t.pump();
    expect(find.text('Get quotes'), findsOneWidget);
    expect(find.text('Demo & prep'), findsNothing);
  });

  testWidgets('starting from a type tile picks its kind', (t) async {
    await _openInRouter(
      t,
      ProjectsTestRepos(),
      const ProjectFormScreen(initialType: 'deck_build'),
    );
    expect(find.text('Ground work'), findsOneWidget); // outdoor template
  });

  testWidgets('Save creates the project with its phases and opens it', (
    t,
  ) async {
    final repos = ProjectsTestRepos();
    await _openInRouter(t, repos, const ProjectFormScreen());
    await _type(t, 'Hall bath refresh');
    await t.enterText(find.byType(TextField).at(3), '6500');
    await t.pump();
    await t.tap(find.byType(SaveButton));
    await t.pumpAndSettle();
    final created = repos.projects.projects.single;
    expect(created.name, 'Hall bath refresh');
    expect(created.workType, 'mixed');
    expect(created.estimatedBudget, 6500);
    expect(repos.projects.createdPhases[created.id], hasLength(5));
    expect(find.text(_detailMarker), findsOneWidget);
  });

  testWidgets('free plan at the limit: Save shows the upgrade sheet', (
    t,
  ) async {
    final repos = ProjectsTestRepos();
    repos.seed(project('a', name: 'One'));
    repos.seed(project('b', name: 'Two', status: 'completed'));
    await _openInRouter(t, repos, const ProjectFormScreen());
    await _type(t, 'Third');
    await t.tap(find.byType(SaveButton));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.limitSheet.headline), findsOneWidget);
    expect(repos.projects.projects, hasLength(2));
  });

  testWidgets('a failed save keeps the form and shows a snackbar', (t) async {
    final repos = ProjectsTestRepos();
    await _openInRouter(t, repos, const ProjectFormScreen());
    await _type(t, 'Hall bath refresh');
    repos.projects.failWith = Exception('boom');
    await t.tap(find.byType(SaveButton));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.saveFailed), findsOneWidget);
    expect(find.text(ProjectsCopy.formTitleNew), findsOneWidget);
    expect(_saveAction(t), isNotNull);
  });

  testWidgets('offline: Save is blocked with a snackbar', (t) async {
    final repos = ProjectsTestRepos();
    await _openInRouter(t, repos, const ProjectFormScreen(), online: false);
    await _type(t, 'Hall bath refresh');
    await t.tap(find.byType(SaveButton));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.needsConnection), findsOneWidget);
    expect(repos.projects.projects, isEmpty);
  });

  group('edit', () {
    testWidgets('shows the saved values and writes the change', (t) async {
      final repos = ProjectsTestRepos();
      final p = project('bath', name: 'Primary bath', budget: 14500);
      repos.seed(p);
      await _openInRouter(t, repos, ProjectFormScreen(existingProject: p));
      expect(find.text(ProjectsCopy.formTitleEdit), findsOneWidget);
      expect(find.text('Primary bath'), findsOneWidget);
      // No photos, cushion or phase template when editing.
      expect(find.text(ProjectsCopy.coverTag), findsNothing);
      expect(find.text(ProjectsCopy.phasesEyebrow), findsNothing);
      await t.enterText(find.byType(TextField).first, 'Primary bath, phase 2');
      await t.pump();
      await t.tap(find.byType(SaveButton));
      await t.pumpAndSettle();
      expect(repos.projects.projects.single.name, 'Primary bath, phase 2');
      expect(find.text(_listMarker), findsOneWidget);
    });

    testWidgets('loads the project from its id', (t) async {
      final repos = ProjectsTestRepos();
      repos.seed(project('bath', name: 'Primary bath'));
      await _openInRouter(t, repos, const ProjectFormScreen(projectId: 'bath'));
      expect(find.text('Primary bath'), findsOneWidget);
    });
  });
}
