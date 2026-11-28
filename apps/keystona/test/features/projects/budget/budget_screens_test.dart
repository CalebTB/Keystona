import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_chip.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';
import 'package:keystona/core/widgets/empty_state.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/projects/screens/budget_category_screen.dart';
import 'package:keystona/features/projects/screens/project_budget_screen.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart_painter.dart';
import 'package:keystona/features/projects/widgets/budget_skeleton.dart';
import 'package:keystona/features/projects/widgets/panels/budget_panel.dart';
import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

/// 390 wide and tall enough that a whole receipt is on screen (taps need the
/// widget inside the viewport).
const TestViewport _tall = TestViewport('tall phone', Size(390, 2400));

Future<void> _open(
  WidgetTester tester,
  Widget screen, {
  required Widget Function(Widget) wrap,
  TestViewport viewport = _tall,
}) async {
  await pumpScreen(tester, () => screen, viewport: viewport, wrap: wrap);
  await tester.pumpAndSettle();
}

/// The two budget routes inside a router, so taps can navigate.
Future<GoRouter> _openRouter(
  WidgetTester tester, {
  required Widget Function(Widget) wrap,
  String initial = '/projects/$kProjectId/budget',
}) async {
  tester.view.physicalSize = _tall.size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/projects/:projectId/budget',
        builder: (_, s) =>
            ProjectBudgetScreen(projectId: s.pathParameters['projectId']!),
        routes: [
          GoRoute(
            path: 'category/:category',
            builder: (_, s) => BudgetCategoryScreen(
              projectId: s.pathParameters['projectId']!,
              category: s.pathParameters['category']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/projects/:projectId',
        builder: (_, _) => const Text('project detail'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(wrap(MaterialApp.router(routerConfig: router)));
  await tester.pumpAndSettle();
  return router;
}

const ProjectBudgetScreen _overview = ProjectBudgetScreen(
  projectId: kProjectId,
);
const BudgetCategoryScreen _fixtures = BudgetCategoryScreen(
  projectId: kProjectId,
  category: 'fixtures',
);
const BudgetCategoryScreen _materials = BudgetCategoryScreen(
  projectId: kProjectId,
  category: 'materials',
);

void main() {
  testWidgets('pull to refresh is the arch', (t) async {
    await _open(t, _overview, wrap: budgetScope());
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
  });

  group('responsive', () {
    testBudgetResponsive(
      'budget overview',
      () => _overview,
      wrap: budgetScope(),
    );
    testBudgetResponsive(
      'category (plain list)',
      () => _fixtures,
      wrap: budgetScope(),
    );
    testBudgetResponsive(
      'category (itemized receipt)',
      () => _materials,
      wrap: budgetScope(budget: materialsBudget()),
    );
    testBudgetResponsive(
      'budget panel',
      () => Scaffold(
        body: SingleChildScrollView(child: BudgetPanel(project: testProject())),
      ),
      wrap: budgetScope(),
    );
  });

  group('overview (BudgetTimeline 5.9)', () {
    testWidgets('shows the total, the over chip and every category', (t) async {
      await _open(t, _overview, wrap: budgetScope());
      expect(find.text(r'$8,420'), findsOneWidget);
      expect(find.text(r'of $14,500'), findsOneWidget);
      expect(find.text(r'$6,080 LEFT · $520 NOT PAID YET'), findsOneWidget);
      expect(find.text(r'FIXTURES $620 OVER'), findsOneWidget);
      expect(find.textContaining('ahead of the plan'), findsOneWidget);
      for (final name in [
        'Labor',
        'Materials',
        'Fixtures',
        'Permits',
        'Contingency',
      ]) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text(r'$4,200 / $7,000'), findsOneWidget);
      expect(find.text(r'$1,620 / $1,000'), findsOneWidget);
      expect(find.text(r'$1,500 set aside'), findsOneWidget);
    });

    testWidgets('draws the chart, its legend and the TODAY line', (t) async {
      await _open(t, _overview, wrap: budgetScope());
      expect(find.byType(BudgetChart), findsOneWidget);
      final paints = t.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(BudgetChart),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(paints.any((p) => p.painter is BudgetChartPainter), isTrue);
      expect(find.text('SPENT'), findsOneWidget);
      expect(find.text('PLAN BY PHASE'), findsOneWidget);
      expect(find.text('FIXTURES'), findsOneWidget); // legend: coral dot
    });

    testWidgets(
      'positions: back left, Edit right, figures right, add centered',
      (t) async {
        await _open(t, _overview, wrap: budgetScope(), viewport: kViewports[1]);
        final width = kViewports[1].size.width;
        expect(
          t.getTopLeft(find.text('Bath renovation')).dx,
          lessThan(width * 0.25),
        );
        expect(t.getTopRight(find.text('Edit')).dx, greaterThan(width * 0.85));
        final figure = t.getTopRight(find.text(r'$4,200 / $7,000')).dx;
        expect(figure, greaterThan(width * 0.7));
        expect(figure, lessThan(width));
        expect(t.getTopLeft(find.text('Labor')).dx, lessThan(width * 0.25));
        // The chip sits inside the gutter, under the amount.
        final chip = find.text(r'FIXTURES $620 OVER');
        expect(t.getTopRight(chip).dx, lessThanOrEqualTo(width));
        expect(
          t.getTopLeft(chip).dy,
          greaterThan(t.getTopLeft(find.text(r'$8,420')).dy),
        );
        expect(
          t.getCenter(find.text('Add an expense')).dx,
          closeTo(width / 2, 40),
        );
      },
    );

    testWidgets('tapping a category opens its page', (t) async {
      await _openRouter(t, wrap: budgetScope());
      await t.tap(find.text('Fixtures'));
      await t.pumpAndSettle();
      expect(find.text('BUDGET · FIXTURES'), findsOneWidget);
      expect(find.text('Budget'), findsOneWidget); // back link
    });

    testWidgets('a big project draws one dot per trip and counts items', (
      t,
    ) async {
      await _open(
        t,
        _overview,
        wrap: budgetScope(
          budget: materialsBudget(),
          project: testProject(budget: 18000),
          phases: const [],
        ),
      );
      expect(
        find.text('ONE DOT PER STORE TRIP · BIGGER = MORE'),
        findsOneWidget,
      );
      expect(find.textContaining('LINES ACROSS 2 TRIPS'), findsOneWidget);
      expect(find.textContaining('5 items'), findsOneWidget);
    });

    testWidgets('Edit opens the budget sheet and saves a category', (t) async {
      final repo = bathBudget();
      await _open(t, _overview, wrap: budgetScope(budget: repo));
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      expect(find.text('Edit budget.'), findsOneWidget);
      // total, labor, materials, fixtures ...
      await t.enterText(find.byType(TextField).at(3), '1500');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('Edit budget.'), findsNothing);
      expect(
        repo.categoryRows
            .firstWhere((c) => c.category == 'fixtures')
            .plannedAmount,
        1500,
      );
    });
  });

  group('states', () {
    testWidgets('skeleton while loading, then the content', (t) async {
      final slow = SlowBudgetRepository();
      await pumpScreen(
        t,
        () => _overview,
        viewport: kViewports[1],
        wrap: budgetScope(budget: slow),
      );
      await t.pump();
      expect(find.byType(BudgetSkeleton), findsOneWidget);
      slow.gate.complete();
      await t.pumpAndSettle();
      expect(find.byType(BudgetSkeleton), findsNothing);
    });

    testWidgets('error with Try again that reloads', (t) async {
      final repo = bathBudget()..failWith = Exception('boom');
      await _open(t, _overview, wrap: budgetScope(budget: repo));
      expect(find.byType(ErrorView), findsOneWidget);
      repo.failWith = null;
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.byType(ErrorView), findsNothing);
      expect(find.text(r'$8,420'), findsOneWidget);
    });

    testWidgets('empty: nothing planned, nothing bought', (t) async {
      await _open(
        t,
        _overview,
        wrap: budgetScope(
          budget: FakeProjectBudgetRepository(),
          project: testProject(budget: null),
          phases: const [],
        ),
      );
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No budget yet'), findsOneWidget);
      expect(find.text('Set aside money'), findsOneWidget);
    });
  });

  group('category (breakdown)', () {
    testWidgets('fixtures: amounts, over pill, purchases newest first', (
      t,
    ) async {
      await _open(t, _fixtures, wrap: budgetScope(), viewport: kViewports[1]);
      expect(find.text('BUDGET · FIXTURES'), findsOneWidget);
      expect(find.text(r'$620 OVER'), findsOneWidget);
      expect(find.text(r'$1,620'), findsOneWidget);
      expect(find.text(r'of $1,000'), findsOneWidget);
      expect(find.text(r'3 PURCHASES · $420 NOT PAID YET'), findsOneWidget);
      expect(find.text(r'WENT OVER ON OCT 1 — TOILET'), findsOneWidget);
      expect(find.text('NOT PAID'), findsOneWidget);
      expect(find.text('PAID'), findsNWidgets(2));
      final trim = t.getTopLeft(find.text('Shower trim kit')).dy;
      expect(trim, lessThan(t.getTopLeft(find.text('36" vanity')).dy));
      // Names at the left, money at the right edge of the card.
      expect(t.getTopLeft(find.text('Toilet')).dx, lessThan(80));
      expect(t.getTopRight(find.text(r'$420')).dx, greaterThan(300));
    });

    testWidgets('cover from contingency moves the money; Undo moves it back', (
      t,
    ) async {
      final repo = bathBudget();
      await _open(t, _fixtures, wrap: budgetScope(budget: repo));
      expect(find.text(r'Fixtures is $620 over.'), findsOneWidget);
      expect(
        find.text(r'Contingency still has $1,500 untouched.'),
        findsOneWidget,
      );
      await t.tap(find.text(r'Cover $620 from contingency'));
      await t.pumpAndSettle();
      expect(repo.moves, [('contingency', 'fixtures', 620.0)]);
      expect(find.text(r'Moved $620 from contingency'), findsOneWidget);
      expect(find.text(r'Cover $620 from contingency'), findsNothing);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(repo.moves.last, ('fixtures', 'contingency', 620.0));
      expect(find.text(r'Cover $620 from contingency'), findsOneWidget);
    });

    testWidgets('contingency has no purchases and no cover button', (t) async {
      await _open(
        t,
        const BudgetCategoryScreen(
          projectId: kProjectId,
          category: 'contingency',
        ),
        wrap: budgetScope(),
      );
      expect(find.text('SAFETY NET'), findsOneWidget);
      expect(find.textContaining('Nothing spent'), findsWidgets);
      expect(find.textContaining('Cover'), findsNothing);
    });

    testWidgets('tapping a purchase edits it; Save updates the row', (t) async {
      final repo = bathBudget();
      await _open(t, _fixtures, wrap: budgetScope(budget: repo));
      await t.tap(find.text('Toilet'));
      await t.pumpAndSettle();
      expect(find.text('Edit expense.'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Toilet'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'Toilet XL');
      await t.pump();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('Edit expense.'), findsNothing);
      expect(repo.itemRows.any((i) => i.name == 'Toilet XL'), isTrue);
      expect(find.text('Toilet XL'), findsOneWidget);
    });

    testWidgets('delete shows Undo; Undo brings the line back', (t) async {
      final repo = bathBudget();
      await _open(t, _fixtures, wrap: budgetScope(budget: repo));
      await t.tap(find.text('Toilet'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Delete this expense'));
      await t.tap(find.text('Delete this expense'));
      await t.pumpAndSettle();
      expect(find.text('Deleted Toilet'), findsOneWidget);
      expect(find.text(r'2 PURCHASES · $420 NOT PAID YET'), findsOneWidget);
      expect(
        repo.itemRows.firstWhere((i) => i.name == 'Toilet').deletedAt,
        isNotNull,
      );

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(
        repo.itemRows.firstWhere((i) => i.name == 'Toilet').deletedAt,
        isNull,
      );
      expect(find.text(r'3 PURCHASES · $420 NOT PAID YET'), findsOneWidget);
    });
  });

  group('category receipt (BudgetScale 5.10)', () {
    testWidgets('by trip: newest open, older folded; totals at the foot', (
      t,
    ) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      expect(find.text('Materials'), findsOneWidget);
      expect(find.text('By trip'), findsOneWidget);
      expect(find.text('By item'), findsOneWidget);
      expect(find.text('MATERIALS · ITEMIZED'), findsOneWidget);
      expect(find.text('JUN 21 · VALLEY LUMBER'), findsOneWidget);
      expect(find.text('3 LINES · NO RECEIPT'), findsOneWidget);
      expect(find.text('2 LINES · RECEIPT SAVED'), findsOneWidget);
      // Newest trip open, the older one folded.
      expect(find.text('Delivery'), findsOneWidget);
      expect(find.text('FLAT FEE'), findsOneWidget);
      expect(find.text('Return · 2×4×8′ stud'), findsOneWidget);
      expect(find.text('Drywall screws, 5 lb'), findsNothing);
      expect(find.text('Open all'), findsOneWidget);

      await t.tap(find.text('Open all'));
      await t.pumpAndSettle();
      expect(find.text('Drywall screws, 5 lb'), findsOneWidget);
      expect(find.text('Fold all'), findsOneWidget);

      expect(find.text('SUBTOTAL'), findsOneWidget);
      expect(find.text(r'$714.84'), findsOneWidget);
      expect(find.text('RETURNS'), findsOneWidget);
      expect(find.text(r'−$25.68'), findsWidgets);
      expect(find.text('LEFT'), findsOneWidget);
      expect(find.text(r'$5,810.84'), findsOneWidget);
    });

    testWidgets('positions: Add at the right edge; totals right, labels left', (
      t,
    ) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      final width = kViewports[1].size.width;
      expect(t.getTopRight(find.text('Add')).dx, greaterThan(width * 0.85));
      expect(t.getTopLeft(find.text('Budget')).dx, lessThan(width * 0.25));
      expect(
        t.getTopLeft(find.text('SUBTOTAL')).dx,
        lessThan(t.getTopRight(find.text(r'$714.84')).dx),
      );
      expect(
        t.getTopRight(find.text(r'$5,810.84')).dx,
        greaterThan(width * 0.6),
      );
      expect(t.getTopLeft(find.text('LEFT')).dx, lessThan(width * 0.3));
    });

    testWidgets('by item: the same stud across trips is one line', (t) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      await t.tap(find.text('By item'));
      await t.pumpAndSettle();
      expect(find.text('124 TOTAL · 100 + 30 − 6 · 2 TRIPS'), findsOneWidget);
      expect(find.text(r'$530.72'), findsOneWidget);
      expect(find.text('Show all'), findsNothing); // only two items
    });

    testWidgets('search narrows the lines; no match says so', (t) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      await t.enterText(find.byType(TextField), 'drywall');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.text('Drywall screws, 5 lb'), findsOneWidget);
      expect(find.text('Delivery').hitTestable(), findsNothing);
      expect(find.text('MATCHING'), findsOneWidget);

      await t.enterText(find.byType(TextField), 'zzz');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.text('Nothing matches “zzz”'), findsOneWidget);
    });

    testWidgets('C9: a search moves the match up, clearing restores', (t) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      final older = find.textContaining('JUN 14');
      final newer = find.textContaining('JUN 21');
      final before = t.getTopLeft(older).dy;
      expect(before, greaterThan(t.getTopLeft(newer).dy));
      await t.enterText(find.byType(TextField), 'drywall');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(older.hitTestable(), findsOneWidget);
      expect(newer.hitTestable(), findsNothing); // fades, takes no hits
      expect(newer, findsOneWidget); // but stays built
      expect(t.getTopLeft(older).dy, lessThan(before)); // took the freed slot
      await t.enterText(find.byType(TextField), '');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(newer.hitTestable(), findsOneWidget);
      expect(t.getTopLeft(older).dy, before);
    });

    testWidgets('tapping a line opens the edit sheet', (t) async {
      await _open(
        t,
        _materials,
        wrap: budgetScope(budget: materialsBudget()),
        viewport: kViewports[1],
      );
      await t.tap(find.text('Delivery'));
      await t.pumpAndSettle();
      expect(find.text('Edit expense.'), findsOneWidget);
    });
  });

  group('add expense (AddExpense 5.16)', () {
    Future<void> openSheet(
      WidgetTester t, {
      required Widget Function(Widget) wrap,
    }) async {
      await _open(t, _overview, wrap: wrap);
      await t.tap(find.text('Add an expense'));
      await t.pumpAndSettle();
      expect(find.text('New expense.'), findsOneWidget);
    }

    testWidgets('Save is off until there is a name and money', (t) async {
      final repo = bathBudget();
      await openSheet(t, wrap: budgetScope(budget: repo));
      final before = repo.itemRows.length;
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('New expense.'), findsOneWidget);
      expect(repo.itemRows, hasLength(before));
    });

    testWidgets('the scan row is hidden (scan is not built)', (t) async {
      await openSheet(t, wrap: budgetScope());
      expect(find.text('Scan a whole receipt'), findsNothing);
      expect(find.text('From Docs'), findsNothing);
      expect(find.text('Take a photo'), findsOneWidget);
    });

    testWidgets('quantity x price saves a line with a trip; Undo removes it', (
      t,
    ) async {
      final repo = bathBudget();
      await openSheet(t, wrap: budgetScope(budget: repo));
      await t.enterText(find.byType(TextField).at(0), 'Grout');
      await t.enterText(find.byType(TextField).at(1), '3');
      await t.enterText(find.byType(TextField).at(2), '12.5');
      await t.enterText(find.byType(TextField).at(3), 'Ace Supply');
      await t.pump();
      expect(find.text(r'$37.50'), findsWidgets);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();

      expect(find.text('New expense.'), findsNothing);
      final saved = repo.itemRows.firstWhere((i) => i.name == 'Grout');
      expect(saved.actualCost, 37.5);
      expect(saved.quantity, 3);
      expect(saved.unitPrice, 12.5);
      expect(saved.category, 'materials');
      expect(saved.isPaid, isTrue);
      expect(saved.tripId, isNotNull);
      expect(repo.tripRows.single.vendor, 'Ace Supply');
      expect(find.text('Added Grout'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(
        repo.itemRows.firstWhere((i) => i.name == 'Grout').deletedAt,
        isNotNull,
      );
    });

    testWidgets('a return is saved negative', (t) async {
      final repo = bathBudget();
      await openSheet(t, wrap: budgetScope(budget: repo));
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Returned tile');
      await t.enterText(find.byType(TextField).at(1), '100');
      await t.pump();
      await t.tap(find.byType(AuroraSwitch).first);
      await t.pump();
      expect(find.text('MONEY BACK'), findsOneWidget);
      expect(find.text(r'−$100.00'), findsWidgets);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final saved = repo.itemRows.firstWhere((i) => i.name == 'Returned tile');
      expect(saved.actualCost, -100);
      expect(saved.isReturn, isTrue);
    });

    testWidgets('shows what it does to the category', (t) async {
      await openSheet(t, wrap: budgetScope());
      await t.tap(find.widgetWithText(FilterPillFace, 'Fixtures'));
      await t.pump();
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Faucet');
      await t.enterText(find.byType(TextField).at(1), '100');
      await t.pump();
      expect(find.text(r'PUTS FIXTURES $720.00 OVER BUDGET'), findsOneWidget);
    });

    testWidgets('bought before: offers the last price and Use fills it', (
      t,
    ) async {
      await _open(
        t,
        _overview,
        wrap: budgetScope(budget: materialsBudget(), phases: const []),
      );
      await t.tap(find.text('Add an expense'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).at(0), '2×4×8′ stud');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.text(r'Bought before · $4.28 each'), findsOneWidget);
      await t.tap(find.text('Use'));
      await t.pump();
      expect(find.widgetWithText(TextField, '4.28'), findsOneWidget);
      expect(find.text(r'Bought before · $4.28 each'), findsNothing);
    });

    testWidgets('offline: Save says so and writes nothing', (t) async {
      final repo = bathBudget();
      await openSheet(t, wrap: budgetScope(budget: repo, online: false));
      final before = repo.itemRows.length;
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Caulk');
      await t.enterText(find.byType(TextField).at(1), '9');
      await t.pump();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.textContaining('offline'), findsWidgets);
      expect(repo.itemRows, hasLength(before));
    });

    testWidgets('Cancel closes the sheet and keeps the screen', (t) async {
      await openSheet(t, wrap: budgetScope());
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('New expense.'), findsNothing);
      expect(find.text(r'$8,420'), findsOneWidget);
    });

    testWidgets('positions: Cancel left, Save right, title between', (t) async {
      await _open(t, _overview, wrap: budgetScope(), viewport: kViewports[1]);
      await t.ensureVisible(find.text('Add an expense'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add an expense'));
      await t.pumpAndSettle();
      final width = kViewports[1].size.width;
      expect(t.getTopLeft(find.text('Cancel')).dx, lessThan(width * 0.2));
      expect(t.getTopRight(find.text('Save')).dx, greaterThan(width * 0.8));
      final title = t.getCenter(find.text('New expense.')).dx;
      expect(title, closeTo(width / 2, 40));
    });
  });

  group('budget panel (ProjectDetail)', () {
    testWidgets('category rows with the money in words', (t) async {
      await _open(
        t,
        Scaffold(
          body: SingleChildScrollView(
            child: BudgetPanel(project: testProject()),
          ),
        ),
        wrap: budgetScope(),
        viewport: kViewports[1],
      );
      expect(find.text(r'$4,200 OF $7,000'), findsOneWidget);
      expect(find.text(r'$1,620 OF $1,000 · $620 OVER'), findsOneWidget);
      expect(find.text(r'$420 OF $500 · $80 LEFT'), findsOneWidget);
      expect(find.text(r'$1,500 SET ASIDE'), findsOneWidget);
      expect(find.text('Open the full budget'), findsOneWidget);
      expect(t.getTopLeft(find.text('Labor')).dx, lessThan(60));
      expect(t.getTopLeft(find.text('Open the full budget')).dx, lessThan(60));
    });
  });
}
