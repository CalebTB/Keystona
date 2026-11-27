import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/offline_banner.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/projects/screens/projects_screen.dart';
import 'package:keystona/features/projects/widgets/projects_empty_view.dart';
import 'package:keystona/features/projects/widgets/projects_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/responsive_harness.dart';
import 'projects_shell_harness.dart';

Future<void> _open(
  WidgetTester tester,
  ProjectsTestRepos repos, {
  bool online = true,
  bool premium = false,
}) async {
  await pumpScreen(
    tester,
    () => const ProjectsScreen(),
    viewport: kViewports[1],
    wrap: projectsScope(repos, online: online, premium: premium),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'pull to refresh is the arch and reloads the list',
    (t) async {
      final repos = busyRepos();
      await _open(t, repos);
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(RefreshIndicator), findsNothing);
      repos.seed(project('late', name: 'Late arrival', workType: 'diy'));
      expect(find.text('Late arrival'), findsNothing);
      await t.fling(find.byType(CustomScrollView), const Offset(0, 300), 1000);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Late arrival'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final online in [false, true]) {
    testWidgets(
      online
          ? 'online: no offline banner'
          : 'offline: one banner at the top, full width',
      (t) async {
        await _open(t, busyRepos(), online: online);
        if (online) {
          expect(find.byKey(OfflineBanner.boxKey), findsNothing);
          return;
        }
        expect(find.byKey(OfflineBanner.boxKey), findsOneWidget);
        expect(find.text('You’re offline'), findsOneWidget);
        expect(find.text('EDITS NEED A CONNECTION'), findsOneWidget);
        final r = t.getRect(find.byKey(OfflineBanner.boxKey));
        final view = t.view.physicalSize / t.view.devicePixelRatio;
        expect(r.left, 0);
        expect(r.width, view.width);
        expect(r.top, 0);
      },
    );
  }

  testShellResponsive(
    'projects tab, busy',
    () => const ProjectsScreen(),
    wrap: projectsScope(busyRepos()),
  );

  testShellResponsive(
    'projects tab, empty showcase',
    () => const ProjectsScreen(),
    wrap: projectsScope(ProjectsTestRepos()),
  );

  testWidgets('groups projects and shows the header counts', (t) async {
    await _open(t, busyRepos());
    expect(find.text('IN PROGRESS · 2'), findsOneWidget);
    expect(find.text('LATER · 2'), findsOneWidget);
    expect(find.text('Fence replacement'), findsOneWidget);
    expect(find.text('Backyard deck'), findsOneWidget);
    expect(find.text('Finished · 1'), findsOneWidget);
    // 5 projects: the search field appears.
    expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
  });

  testWidgets('search is hidden under five projects', (t) async {
    final repos = busyRepos();
    repos.projects.projects.removeWhere((p) => p.id == 'done');
    await _open(t, repos);
    expect(find.byIcon(CupertinoIcons.search), findsNothing);
  });

  testWidgets('the + button sits at the right edge, the title at the left', (
    t,
  ) async {
    await _open(t, busyRepos());
    final add = t.getCenter(find.byIcon(CupertinoIcons.add));
    final title = t.getTopLeft(find.text(ProjectsCopy.title));
    expect(add.dx, greaterThan(kViewports[1].size.width * 0.8));
    expect(title.dx, lessThan(kViewports[1].size.width * 0.15));
  });

  testWidgets('a missed start becomes the one Next step card', (t) async {
    await _open(t, busyRepos());
    expect(find.text('NEXT STEP · FENCE REPLACEMENT'), findsOneWidget);
    expect(find.text('Reschedule Order materials'), findsOneWidget);
    expect(find.text(ProjectsCopy.snooze), findsOneWidget);
    // No contractor with a phone: the primary button opens the project.
    expect(find.text(ProjectsCopy.openProject), findsOneWidget);
  });

  testWidgets('snooze hides the step and Undo brings it back', (t) async {
    await _open(t, busyRepos());
    await t.tap(find.text(ProjectsCopy.snooze));
    await t.pumpAndSettle();
    expect(find.text('Reschedule Order materials'), findsNothing);
    expect(find.text(ProjectsCopy.snoozed(3)), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.text('Reschedule Order materials'), findsOneWidget);
  });

  testWidgets('empty: showcase, type tiles and the free plan note', (t) async {
    await _open(t, ProjectsTestRepos());
    expect(find.byType(ProjectsEmptyView), findsOneWidget);
    expect(find.text(ProjectsCopy.emptyEyebrow), findsOneWidget);
    expect(find.text('Bathroom'), findsOneWidget);
    expect(find.text('FREE PLAN INCLUDES 2 PROJECTS'), findsOneWidget);
  });

  testWidgets('premium hides the free plan note', (t) async {
    await _open(t, ProjectsTestRepos(), premium: true);
    expect(find.textContaining('FREE PLAN'), findsNothing);
  });

  testWidgets('skeleton while loading', (t) async {
    final slow = SlowProjectsRepository();
    await pumpScreen(
      t,
      () => const ProjectsScreen(),
      viewport: kViewports[1],
      wrap: projectsScope(ProjectsTestRepos(projects: slow)),
    );
    expect(find.byType(ProjectsSkeleton), findsOneWidget);
    // C10: the skeleton hands over to the content through the switcher.
    expect(find.byType(AuroraSkeletonSwitcher), findsOneWidget);
    slow.gate.complete();
    await t.pumpAndSettle();
    expect(find.byType(ProjectsSkeleton), findsNothing);
  });

  testWidgets('error with retry', (t) async {
    final repos = ProjectsTestRepos();
    repos.projects.failWith = Exception('boom');
    await _open(t, repos);
    expect(find.byType(ErrorView), findsOneWidget);
    repos.projects.failWith = null;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.byType(ErrorView), findsNothing);
  });

  testWidgets('free plan at the limit: + opens the upgrade sheet', (t) async {
    final repos = ProjectsTestRepos();
    repos.seed(project('a', name: 'One'));
    repos.seed(project('b', name: 'Two', status: 'completed'));
    await _open(t, repos);
    await t.tap(find.byIcon(CupertinoIcons.add));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.limitSheet.headline), findsOneWidget);
  });

  testWidgets('offline: + shows the connection snackbar', (t) async {
    final repos = ProjectsTestRepos();
    repos.seed(project('a', name: 'One'));
    await _open(t, repos, online: false);
    await t.tap(find.byIcon(CupertinoIcons.add));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.needsConnection), findsOneWidget);
  });

  testWidgets('search filters by name and shows no-match', (t) async {
    await _open(t, busyRepos());
    await t.enterText(find.byType(TextField), 'fence');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text('Fence replacement'), findsOneWidget);
    expect(find.text('Kitchen backsplash'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text(ProjectsCopy.noMatchTitle), findsOneWidget);
  });
}
