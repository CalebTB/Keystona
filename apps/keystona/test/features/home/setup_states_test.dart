import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/home/widgets/setup/home_empty_plain_body.dart';
import 'package:keystona/features/home/widgets/setup/home_mid_setup_body.dart';
import 'package:keystona/features/home/widgets/setup/home_sparse_body.dart';

import '../../support/home_fixtures.dart';
import '../../support/responsive_harness.dart';

/// Records `hideSetupGuide` instead of reaching the repository.
class _FakeHomeNotifier extends HomeNotifier {
  _FakeHomeNotifier(this.initial, this.calls);

  final HomeSnapshot initial;
  final List<String> calls;

  @override
  Future<HomeSnapshot> build() async => initial;

  @override
  Future<void> hideSetupGuide() async => calls.add('hide');
}

const double _pagePad = 16;
const double _minTouch = 44;
const double _edgeSlack = 24;

Widget _page(Widget body) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: _pagePad),
    child: body,
  ),
);

Widget _scope(Widget child, {List<String>? calls, HomeSnapshot? snapshot}) {
  return ProviderScope(
    overrides: [
      if (calls != null && snapshot != null)
        homeProvider.overrideWith(() => _FakeHomeNotifier(snapshot, calls)),
    ],
    child: child,
  );
}

/// Pumps [body] in a router so taps can push. Returns the pushed locations.
Future<List<String>> _pumpRouted(
  WidgetTester tester,
  Widget body, {
  List<String>? hideCalls,
  HomeSnapshot? snapshot,
}) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final visited = <String>[];
  Page<void> stub(GoRouterState s) {
    visited.add(s.uri.toString());
    return const MaterialPage<void>(child: Scaffold(body: Text('pushed')));
  }

  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => _page(body)),
      for (final path in [
        AppRoutes.homeSystemsAdd,
        AppRoutes.maintenanceReview,
        AppRoutes.emergency,
        AppRoutes.documentsUpload,
        AppRoutes.homeProfile,
        AppRoutes.homeScan,
        AppRoutes.maintenanceCreate,
        AppRoutes.onboardingProperty,
      ])
        GoRoute(path: path, pageBuilder: (_, s) => stub(s)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    _scope(
      MaterialApp.router(
        routerConfig: router,
        // The coral pulse dot repeats forever; reduced motion lets
        // pumpAndSettle finish.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
      calls: hideCalls,
      snapshot: snapshot,
    ),
  );
  await tester.pump();
  return visited;
}

Future<Size> _pump390(
  WidgetTester tester,
  Widget body, {
  List<String>? calls,
  HomeSnapshot? snapshot,
}) async {
  await pumpScreen(
    tester,
    () => _page(body),
    viewport: kViewports[1],
    wrap: (app) => _scope(app, calls: calls, snapshot: snapshot),
  );
  return kViewports[1].size;
}

void main() {
  final empty = HomeFixtures.emptyPlain();
  final mid = HomeFixtures.midSetup();
  final sparse = HomeFixtures.sparse();

  group('HomeEmptyPlainBody', () {
    testResponsive(
      'renders without overflow',
      () => _page(HomeEmptyPlainBody(snapshot: empty)),
      wrap: _scope,
    );

    testWidgets('copy, positions and tap targets', (tester) async {
      final size = await _pump390(tester, HomeEmptyPlainBody(snapshot: empty));
      expect(find.text('HOME HEALTH'), findsOneWidget);
      expect(find.text('Add your systems to get your score'), findsOneWidget);
      expect(find.text('GET SET UP'), findsOneWidget);
      expect(find.text('Three steps to your first score'), findsOneWidget);
      expect(find.text('0 OF 3 DONE'), findsOneWidget);
      expect(find.text("Add your home's systems"), findsOneWidget);
      expect(find.text('Add one document'), findsOneWidget);
      expect(find.text('Set up emergency shutoffs'), findsOneWidget);
      expect(find.text('HVAC, WATER HEATER, ROOF · 3 MIN'), findsOneWidget);

      // Count at the right edge, heading at the left edge.
      expect(
        tester.getTopRight(find.text('0 OF 3 DONE')).dx,
        closeTo(size.width - _pagePad, 1),
      );
      expect(
        tester.getTopLeft(find.text('Three steps to your first score')).dx,
        closeTo(_pagePad, 1),
      );

      // CTA is full width and centered.
      final cta = find.text('Start with your systems');
      expect(cta, findsOneWidget);
      expect(tester.getCenter(cta).dx, closeTo(size.width / 2, 1));
      final button = find.ancestor(of: cta, matching: find.byType(Container));
      expect(
        tester.getSize(button.first).width,
        closeTo(size.width - 2 * _pagePad, 1),
      );

      // Chevrons at the right edge of the list, rows at least 44 tall.
      for (final chevron
          in find.byIcon(Icons.chevron_right_rounded).evaluate()) {
        final right = tester.getTopRight(find.byWidget(chevron.widget)).dx;
        expect(right, greaterThan(size.width - _pagePad - _edgeSlack));
      }
      for (final title in [
        "Add your home's systems",
        'Add one document',
        'Set up emergency shutoffs',
      ]) {
        final row = find.ancestor(
          of: find.text(title),
          matching: find.byType(ConstrainedBox),
        );
        expect(
          tester.getSize(row.first).height,
          greaterThanOrEqualTo(_minTouch),
        );
      }
      expect(tester.getSize(cta).height, greaterThan(0));
    });

    testWidgets('no hero and no quick actions on day one', (tester) async {
      await _pump390(tester, HomeEmptyPlainBody(snapshot: empty));
      expect(find.text('Scan'), findsNothing);
      expect(find.text('Emergency'), findsNothing);
      expect(find.text('Add task'), findsNothing);
      expect(find.text('+ ADD MORE'), findsNothing);
    });

    testWidgets('tapping a step and the CTA opens its route', (tester) async {
      final visited = await _pumpRouted(
        tester,
        HomeEmptyPlainBody(snapshot: empty),
      );
      await tester.tap(find.text('Add one document'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.documentsUpload);

      final router = GoRouter.of(tester.element(find.text('pushed')));
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start with your systems'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.homeSystemsAdd);
    });
  });

  group('No home yet (new account)', () {
    final noHome = HomeFixtures.noHome();

    testWidgets('shows the three day-one steps, not "set up"', (tester) async {
      await _pump390(tester, HomeEmptyPlainBody(snapshot: noHome));
      expect(find.text('Three steps to your first score'), findsOneWidget);
      expect(find.text('0 OF 3 DONE'), findsOneWidget);
      expect(find.text("Add your home's systems"), findsOneWidget);
      expect(find.text('Add one document'), findsOneWidget);
      expect(find.text('Set up emergency shutoffs'), findsOneWidget);
      expect(find.text('Start with your systems'), findsOneWidget);
      expect(find.text('Your home is set up.'), findsNothing);
      expect(find.text('See my home'), findsNothing);
    });

    testWidgets('an empty checklist never reads as finished', (tester) async {
      await _pump390(
        tester,
        HomeEmptyPlainBody(snapshot: noHome.copyWith(setupSteps: const [])),
      );
      expect(find.text('Your home is set up.'), findsNothing);
    });

    testWidgets('every step starts by adding the home', (tester) async {
      final visited = await _pumpRouted(
        tester,
        HomeEmptyPlainBody(snapshot: noHome),
      );
      await tester.tap(find.text('Add one document'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.onboardingProperty);

      GoRouter.of(tester.element(find.text('pushed'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start with your systems'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.onboardingProperty);
    });
  });

  group('HomeMidSetupBody', () {
    testResponsive(
      'renders without overflow',
      () => _page(HomeMidSetupBody(snapshot: mid)),
      wrap: _scope,
    );

    testWidgets('copy and positions', (tester) async {
      final size = await _pump390(tester, HomeMidSetupBody(snapshot: mid));
      expect(find.text('FIRST 30 DAYS'), findsOneWidget);
      expect(find.text('MAINT 0 · DOCS 0 · EMERG 20'), findsOneWidget);
      expect(find.text('SET UP YOUR HOME'), findsOneWidget);
      expect(find.text('1 of 4 done'), findsOneWidget);
      expect(find.text('ABOUT 5 MIN LEFT'), findsOneWidget);
      expect(
        find.text(
          'Each step fills a ring above. Your score shows up after 30 days.',
        ),
        findsOneWidget,
      );
      expect(find.text('Scan your systems'), findsOneWidget);
      expect(find.text('FURNACE + WATER HEATER ADDED'), findsOneWidget);
      expect(find.text('Review your reminders'), findsOneWidget);
      expect(find.text('WE SUGGESTED 24 · 2 MIN'), findsOneWidget);
      expect(find.text('Find your shutoffs'), findsOneWidget);
      expect(find.text('WATER DONE · GAS AND ELECTRIC LEFT'), findsOneWidget);
      expect(find.text('Add one document'), findsOneWidget);
      expect(find.text('+ ADD MORE'), findsOneWidget);

      // "1 of 4 done" at the left, minutes at the right edge of the card.
      expect(
        tester.getTopLeft(find.text('1 of 4 done')).dx,
        lessThan(size.width / 3),
      );
      expect(
        tester.getTopRight(find.text('ABOUT 5 MIN LEFT')).dx,
        greaterThan(size.width - _pagePad - _edgeSlack * 2),
      );

      // Hide link is centered and tall enough to tap.
      final hide = find.text('Hide the setup guide');
      expect(tester.getCenter(hide).dx, closeTo(size.width / 2, 1));
      final hideBox = find.ancestor(of: hide, matching: find.byType(Container));
      expect(
        tester.getSize(hideBox.first).height,
        greaterThanOrEqualTo(_minTouch),
      );

      // Order: hero, card, hide link, quick actions.
      final heroY = tester.getTopLeft(find.text('FIRST 30 DAYS')).dy;
      final cardY = tester.getTopLeft(find.text('1 of 4 done')).dy;
      final hideY = tester.getTopLeft(hide).dy;
      final quickY = tester.getTopLeft(find.text('Scan')).dy;
      expect(heroY, lessThan(cardY));
      expect(cardY, lessThan(hideY));
      expect(hideY, lessThan(quickY));
      expect(find.text('Coming up · 0'), findsNothing);
    });

    testWidgets('Hide the setup guide calls hideSetupGuide', (tester) async {
      final calls = <String>[];
      await _pump390(
        tester,
        HomeMidSetupBody(snapshot: mid),
        calls: calls,
        snapshot: mid,
      );
      await tester.tap(find.text('Hide the setup guide'));
      await tester.pump();
      expect(calls, ['hide']);
    });

    testWidgets('steps and quick actions open their routes', (tester) async {
      final visited = await _pumpRouted(
        tester,
        HomeMidSetupBody(snapshot: mid),
      );
      await tester.tap(find.text('Review your reminders'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.maintenanceReview);
      GoRouter.of(tester.element(find.text('pushed'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find your shutoffs'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.emergency);
    });
  });

  group('HomeSparseBody', () {
    testResponsive(
      'renders without overflow',
      () => _page(HomeSparseBody(snapshot: sparse)),
      wrap: _scope,
    );

    testWidgets('copy and positions', (tester) async {
      final size = await _pump390(tester, HomeSparseBody(snapshot: sparse));
      expect(find.text('DAY 19 OF 30'), findsOneWidget);
      expect(find.text('MAINT 100 · DOCS 27 · EMERG 20'), findsOneWidget);
      expect(find.text('FINISH SETTING UP'), findsOneWidget);
      expect(find.text('2 steps left · about 3 min'), findsOneWidget);
      expect(
        find.text('NEXT · FIND YOUR GAS AND ELECTRIC SHUTOFFS'),
        findsOneWidget,
      );
      expect(find.text('Coming up · 2'), findsOneWidget);
      expect(find.text('Insights · 1'), findsOneWidget);
      expect(find.text('Done · 0'), findsOneWidget);
      expect(find.text('Replace HVAC air filter'), findsOneWidget);
      expect(find.textContaining('That’s all for now.'), findsOneWidget);
      expect(find.text('See all 2 tasks'), findsNothing);

      // "Hide" sits at the right edge, level with the eyebrow.
      final hide = find.text('Hide');
      expect(tester.getTopRight(hide).dx, closeTo(size.width - _pagePad, 1));
      expect(
        tester.getCenter(hide).dy,
        closeTo(tester.getCenter(find.text('FINISH SETTING UP')).dy, 2),
      );
      final hideBox = find.ancestor(of: hide, matching: find.byType(Container));
      expect(
        tester.getSize(hideBox.first).height,
        greaterThanOrEqualTo(_minTouch),
      );

      // One-liner above quick actions above the panel.
      final lineY = tester
          .getTopLeft(find.text('2 steps left · about 3 min'))
          .dy;
      final quickY = tester.getTopLeft(find.text('Scan')).dy;
      final panelY = tester.getTopLeft(find.text('Coming up · 2')).dy;
      expect(lineY, lessThan(quickY));
      expect(quickY, lessThan(panelY));
    });

    testWidgets('Hide calls hideSetupGuide', (tester) async {
      final calls = <String>[];
      await _pump390(
        tester,
        HomeSparseBody(snapshot: sparse),
        calls: calls,
        snapshot: sparse,
      );
      await tester.tap(find.text('Hide'));
      await tester.pump();
      expect(calls, ['hide']);
    });

    testWidgets('the one-liner opens the next step', (tester) async {
      final visited = await _pumpRouted(
        tester,
        HomeSparseBody(snapshot: sparse),
      );
      await tester.tap(find.text('2 steps left · about 3 min'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.emergency);
    });
  });
}
