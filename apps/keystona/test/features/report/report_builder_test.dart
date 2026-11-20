import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';
import 'package:keystona/features/home_profile/screens/home_profile_screen.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_overview.dart';
import 'package:keystona/features/projects/providers/projects_provider.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/providers/report_draft_provider.dart';
import 'package:keystona/features/report/providers/report_providers.dart';
import 'package:keystona/features/report/report_builder_copy.dart';
import 'package:keystona/features/report/screens/report_builder_screen.dart';
import 'package:keystona/features/report/services/report_presets.dart';

import '../../support/fake_report_repository.dart';
import '../../support/report_fixtures.dart';
import '../../support/responsive_harness.dart';
import '../home_profile/track_a/router_support.dart';
import '../home_profile/track_a/track_a_support.dart';

class _FakeProjects extends ProjectsNotifier {
  _FakeProjects(this.items);
  final List<ProjectOverview> items;

  @override
  Future<List<ProjectOverview>> build() async => items;
}

ProjectOverview _project(String id, String name, String status) =>
    ProjectOverview(
      project: Project(
        id: id,
        propertyId: 'p1',
        userId: 'u1',
        name: name,
        projectType: 'general_renovation',
        status: status,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );

Map<String, dynamic> _entry(
  String id,
  String name,
  num cost, {
  bool ownerReported = false,
  List<String> contractors = const ['Ridgeline Electric'],
}) => {
  'id': id,
  'name': name,
  'status': 'completed',
  'started_on': '2026-04-19',
  'finished_on': '2026-05-24',
  'duration_days': 35,
  'cost': cost,
  'photo_count': ownerReported ? 0 : 6,
  'contractors': contractors,
  'docs': {
    'paid_lines': 3,
    'documented_lines': ownerReported ? 0 : 3,
    'has_permit': !ownerReported,
    'has_warranty': !ownerReported,
    'owner_reported': ownerReported,
  },
};

ReportSnapshot _snapshot() {
  final json = ReportFixtures.homeJson(ReportPurpose.sell);
  json['improvements'] = {
    'items': [
      _entry('a1', 'Central AC replacement', 6450),
      _entry(
        'a2',
        'Hall closet shelving',
        310,
        ownerReported: true,
        contractors: const [],
      ),
    ],
  };
  return ReportSnapshot.fromJson(json);
}

List<Override> _overrides({bool premium = true}) => [
  ...homeOverrides(
    FakePropertyRepository(sampleProperty()),
    FakeHomeItemsRepository(sampleItems()),
    premium: premium,
  ),
  reportRepositoryProvider.overrideWithValue(
    FakeReportRepository(homeSnapshot: _snapshot()),
  ),
  projectsProvider.overrideWith(
    () => _FakeProjects([
      _project('a1', 'Central AC replacement', 'completed'),
      _project('a2', 'Hall closet shelving', 'completed'),
      _project('a3', 'Primary bath renovation', 'in_progress'),
      _project('a4', 'Dropped deck', 'cancelled'),
    ]),
  ),
];

Future<void> _pumpBuilder(
  WidgetTester tester, {
  List<String>? visited,
  TestViewport? viewport,
  double scale = 1,
}) => pumpRouter(
  tester,
  stubRouter(
    const ReportBuilderScreen(),
    visited ?? [],
    routes: [AppRoutes.reportPreview, AppRoutes.documentsUpload],
  ),
  _overrides(),
  viewport: viewport,
  textScale: scale,
);

void main() {
  final width = kViewports[1].size.width;

  testScreenResponsive(
    'ReportBuilderScreen',
    () => const ReportBuilderScreen(),
    _overrides,
  );

  testWidgets('purpose cards sit in a 2x2 grid', (tester) async {
    await _pumpBuilder(tester);
    Rect card(String title) => tester.getRect(find.text(title));
    final sell = card('Selling my home');
    final insurance = card('Insurance or a claim');
    final refi = card('Refinance or appraisal');
    final me = card('Just for me');
    expect(sell.top, insurance.top);
    expect(refi.top, me.top);
    expect(sell.left, lessThan(insurance.left));
    expect(refi.left, sell.left);
    expect(refi.top, greaterThan(sell.top));
  });

  testWidgets('switches sit at the right edge and the page count too', (
    tester,
  ) async {
    await _pumpBuilder(tester);
    final switches = find.byType(AuroraSwitch);
    expect(switches, findsNWidgets(10));
    for (var i = 0; i < 10; i++) {
      final right = tester.getRect(switches.at(i)).right;
      expect(right, greaterThan(width * 0.8));
      expect(right, lessThanOrEqualTo(width));
    }
    final pages = tester.getRect(find.text('3 PAGES').first);
    expect(pages.right, greaterThan(width * 0.8));
  });

  testWidgets('Choose projects shows only while Improvements is on', (
    tester,
  ) async {
    await _pumpBuilder(tester);
    expect(find.text(ReportBuilderCopy.chooseProjects), findsOneWidget);
    await tester.ensureVisible(find.byType(AuroraSwitch).at(2));
    await tester.pump();
    await tester.tap(find.byType(AuroraSwitch).at(2));
    await tester.pumpAndSettle();
    expect(find.text(ReportBuilderCopy.chooseProjects), findsNothing);
    expect(find.text('OFF'), findsWidgets);
  });

  testWidgets('Preview spans the content width and opens the preview', (
    tester,
  ) async {
    final visited = <String>[];
    await _pumpBuilder(tester, visited: visited);
    final button = find.textContaining('Preview ·');
    await tester.scrollUntilVisible(button, 200);
    final rect = tester.getRect(
      find.ancestor(of: button, matching: find.byType(Container)).first,
    );
    expect(rect.width, greaterThan(width - 40));
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(visited, contains(AppRoutes.reportPreview));
  });

  testWidgets('projects: defaults, cost at the edge, Done top right', (
    tester,
  ) async {
    await _pumpBuilder(tester);
    await tester.ensureVisible(find.text(ReportBuilderCopy.chooseProjects));
    await tester.pump();
    await tester.tap(find.text(ReportBuilderCopy.chooseProjects));
    await tester.pumpAndSettle();
    expect(find.text('Central AC replacement'), findsOneWidget);
    expect(find.text('Dropped deck'), findsNothing);
    expect(find.text(ReportBuilderCopy.ownerReported), findsOneWidget);
    expect(find.text(ReportBuilderCopy.padded), findsOneWidget);
    expect(find.text('\$6,450'), findsOneWidget);
    expect(
      tester.getRect(find.text('\$6,450')).right,
      greaterThan(width * 0.8),
    );
    final done = tester.getRect(find.text(ReportBuilderCopy.sheetDone));
    expect(done.right, greaterThan(width * 0.8));
    final sheetTop = tester
        .getRect(find.text(ReportBuilderCopy.sheetTitle))
        .top;
    expect((done.top - sheetTop).abs(), lessThan(40));
    // The in-progress project is offered but off.
    expect(find.text('Primary bath renovation'), findsOneWidget);
    final off = tester.widget<AuroraSwitch>(find.byType(AuroraSwitch).last);
    expect(off.value, isFalse);
  });

  testWidgets('Done applies the picks to the draft', (tester) async {
    await _pumpBuilder(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReportBuilderScreen)),
    );
    await tester.ensureVisible(find.text(ReportBuilderCopy.chooseProjects));
    await tester.pump();
    await tester.tap(find.text(ReportBuilderCopy.chooseProjects));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hall closet shelving'));
    await tester.pump();
    await tester.tap(find.byType(AuroraSwitch).last);
    await tester.pump();
    await tester.tap(find.text(ReportBuilderCopy.sheetDone));
    await tester.pumpAndSettle();
    final draft = container.read(reportDraftProvider('p1'));
    expect(draft.projectIds, containsAll(['a1', 'a2']));
    expect(draft.includeInProgress, isTrue);
  });

  test('a draft never leaks to another property', () {
    final container = ProviderContainer(retry: noAutomaticRetry);
    addTearDown(container.dispose);
    container.listen(reportDraftProvider('one'), (_, _) {});
    container
        .read(reportDraftProvider('one').notifier)
        .setPurpose(ReportPurpose.me);
    expect(
      container.read(reportDraftProvider('one')).purpose,
      ReportPurpose.me,
    );
    expect(
      container.read(reportDraftProvider('two')),
      ReportPresets.forPurpose(ReportPurpose.sell),
    );
  });

  test('purpose overrides are remembered per purpose', () {
    final container = ProviderContainer(retry: noAutomaticRetry);
    addTearDown(container.dispose);
    container.listen(reportDraftProvider('one'), (_, _) {});
    container.read(reportDraftProvider('one').notifier)
      ..setSection(ReportSection.log, true)
      ..setPurpose(ReportPurpose.insurance)
      ..setPurpose(ReportPurpose.sell);
    expect(container.read(reportDraftProvider('one')).sections.log, isTrue);
  });

  testWidgets('Home profile card: free goes to the paywall', (tester) async {
    final visited = <String>[];
    await pumpRouter(
      tester,
      stubRouter(
        const HomeProfileScreen(),
        visited,
        routes: [AppRoutes.settingsPremium, AppRoutes.reportBuilder],
      ),
      [..._overrides(premium: false)],
    );
    final card = find.text(ReportBuilderCopy.cardTitle);
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(visited, contains(AppRoutes.settingsPremium));
    expect(visited, isNot(contains(AppRoutes.reportBuilder)));
  });

  testWidgets('Home profile card: Premium opens the builder', (tester) async {
    final visited = <String>[];
    await pumpRouter(
      tester,
      stubRouter(
        const HomeProfileScreen(),
        visited,
        routes: [AppRoutes.settingsPremium, AppRoutes.reportBuilder],
      ),
      _overrides(),
    );
    final card = find.text(ReportBuilderCopy.cardTitle);
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(visited, contains(AppRoutes.reportBuilder));
  });

  testWidgets('a project id from the share sheet is preselected once', (
    tester,
  ) async {
    await pumpRouter(
      tester,
      stubRouter(
        const ReportBuilderScreen(preselectProjectId: 'a2'),
        [],
        routes: [AppRoutes.reportPreview],
      ),
      _overrides(),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReportBuilderScreen)),
    );
    final draft = container.read(reportDraftProvider('p1'));
    expect(draft.sections.improvements, isTrue);
    expect(draft.projectIds, contains('a2'));
    expect(draft.projectIds.where((id) => id == 'a2'), hasLength(1));
  });

  testWidgets('direct visit by a free user goes to the paywall', (
    tester,
  ) async {
    final visited = <String>[];
    await pumpRouter(
      tester,
      stubRouter(
        const ReportBuilderScreen(),
        visited,
        routes: [AppRoutes.settingsPremium],
      ),
      _overrides(premium: false),
    );
    await tester.pumpAndSettle();
    expect(visited, contains(AppRoutes.settingsPremium));
  });
}
