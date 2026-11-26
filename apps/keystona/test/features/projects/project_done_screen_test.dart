import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/project_share_copy.dart';
import 'package:keystona/features/projects/projects_copy.dart';
import 'package:keystona/features/projects/screens/project_detail_screen.dart';
import 'package:keystona/features/projects/screens/project_done_screen.dart';
import 'package:keystona/features/report/providers/report_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_report_repository.dart';
import '../../support/responsive_harness.dart';
import 'projects_shell_harness.dart';

ProjectsTestRepos _repos({double spent = 2240, String? nextTime}) {
  final repos = ProjectsTestRepos();
  repos.seed(
    project(
      'guest',
      name: 'Guest bath refresh',
      status: 'completed',
      budget: 2500,
      spent: spent,
      plannedStart: DateTime(2026, 4, 20),
      plannedEnd: DateTime(2026, 5, 18),
      actualStart: DateTime(2026, 4, 20),
      actualEnd: DateTime(2026, 5, 24),
      nextTime: nextTime,
    ),
    [
      phase('g1', 'guest', 'Demo', 1, status: 'completed'),
      phase('g2', 'guest', 'Tile', 2, status: 'completed'),
      phase('g3', 'guest', 'Finish', 3, status: 'completed'),
    ],
  );
  // The banner and stats read the budget summary (the items), not the
  // denormalized project columns.
  repos.budget.totals['guest'] = 2500;
  repos.budget.itemRows.addAll([
    for (final (i, category) in ['materials', 'labor'].indexed)
      ProjectBudgetItem(
        id: 'spend-$i',
        projectId: 'guest',
        userId: 'user-1',
        name: category,
        category: category,
        actualCost: i == 0 ? spent - 1000 : 1000,
        createdAt: DateTime(2026, 4, 20),
        updatedAt: DateTime(2026, 4, 20),
      ),
  ]);
  return repos;
}

/// The Share sheet reads the report repository; the fake keeps it off
/// Supabase. Overrides must share the projects scope: providers that are not
/// overridden in a nested scope resolve against the root.
Widget Function(Widget) _scope(ProjectsTestRepos repos) => projectsScope(
  repos,
  extraOverrides: [
    reportRepositoryProvider.overrideWithValue(FakeReportRepository()),
  ],
);

Future<void> _open(WidgetTester tester, ProjectsTestRepos repos) async {
  await pumpScreen(
    tester,
    () => const ProjectDoneScreen(projectId: 'guest'),
    viewport: kViewports[1],
    wrap: _scope(repos),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pull to refresh is the arch', (t) async {
    await _open(t, _repos());
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsNothing);
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testShellResponsive(
    'finished project',
    () => const ProjectDoneScreen(projectId: 'guest'),
    wrap: _scope(_repos(nextTime: 'Order 15% extra tile.')),
  );

  testWidgets('the banner, eyebrow and stats', (t) async {
    await _open(t, _repos());
    expect(find.text('Guest bath refresh'), findsOneWidget);
    expect(find.textContaining('FINISHED MAY 24, 2026'), findsOneWidget);
    expect(find.text('Done — and \$260 under budget'), findsOneWidget);
    expect(find.text(ProjectsCopy.bannerBody), findsOneWidget);
    expect(find.text('\$2,240'), findsOneWidget);
    expect(find.text('OF \$2,500'), findsOneWidget);
    expect(find.text('3 of 3'), findsOneWidget);
  });

  testWidgets('over budget says so in words', (t) async {
    await _open(t, _repos(spent: 2800));
    expect(find.text('Done — \$300 over budget'), findsOneWidget);
  });

  testWidgets('Share opens the ProjectShare sheet, at the right edge', (
    t,
  ) async {
    await _open(t, _repos());
    final share = t.getTopRight(find.text(ProjectsCopy.share));
    expect(share.dx, greaterThan(kViewports[1].size.width * 0.6));
    await t.tap(find.text(ProjectsCopy.share));
    await t.pumpAndSettle();
    expect(find.text(ProjectShareCopy.title), findsOneWidget);
    expect(find.text(ProjectShareCopy.pageTitle), findsOneWidget);
  });

  testWidgets('next time: empty prompt, then a saved note', (t) async {
    final repos = _repos();
    await _open(t, repos);
    expect(find.text(ProjectsCopy.nextTimeEmpty), findsOneWidget);
    await t.tap(find.text(ProjectsCopy.nextTimeEmpty));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Rent the wet saw.');
    await t.tap(find.text(ProjectsCopy.nextTimeSave));
    await t.pumpAndSettle();
    expect(repos.projects.projects.single.nextTimeNotes, 'Rent the wet saw.');
    expect(find.text('Rent the wet saw.'), findsOneWidget);
  });

  testWidgets('a project that is not finished shows the detail screen', (
    t,
  ) async {
    final repos = ProjectsTestRepos();
    repos.seed(project('guest', name: 'Still going'));
    await _open(t, repos);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  });
}
