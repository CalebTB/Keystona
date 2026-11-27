import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/widgets/aurora/aurora_flash.dart';
import 'package:keystona/features/projects/budget_copy.dart';
import 'package:keystona/features/projects/providers/budget_expense_draft.dart';
import 'package:keystona/features/projects/providers/project_budget_provider.dart';
import 'package:keystona/features/projects/screens/budget_category_screen.dart';

import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

const TestViewport _tall = TestViewport('tall phone', Size(390, 2400));

Future<void> _open(
  WidgetTester t,
  String category,
  dynamic Function() makeRepo,
) async {
  // The fake repository numbers new lines from 1: push the harness's own ids
  // past that so a saved line never replaces a seeded one.
  for (var i = 0; i < 40; i++) {
    testItem('x', 'x', 1);
  }
  final repo = makeRepo();
  debugMotionLoopsEnabled = false;
  await pumpScreen(
    t,
    () => BudgetCategoryScreen(projectId: kProjectId, category: category),
    viewport: _tall,
    wrap: budgetScope(budget: repo),
  );
  for (var i = 0; i < 30; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _add(WidgetTester t, ExpenseDraft draft) async {
  final container = ProviderScope.containerOf(
    t.element(find.byType(BudgetCategoryScreen)),
  );
  await container
      .read(projectBudgetProvider(kProjectId).notifier)
      .addExpense(draft);
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

Finder get _activeFlash =>
    find.byWidgetPredicate((w) => w is AuroraFlash && w.active);

/// The height factor of the SizeTransition around [text].
double _grow(WidgetTester t, String text) {
  final size = find.ancestor(
    of: find.text(text),
    matching: find.byType(SizeTransition),
  );
  // The smallest factor of every grow-in around the text (line and trip).
  return t
      .widgetList<SizeTransition>(size)
      .map((w) => w.sizeFactor.value)
      .reduce((a, b) => a < b ? a : b);
}

void main() {
  group('B4 in the receipt view', () {
    testWidgets('a new line in a folded trip opens it, grows in and flashes', (
      t,
    ) async {
      await _open(t, 'materials', materialsBudget);
      expect(_activeFlash, findsNothing);
      await _add(
        t,
        ExpenseDraft(
          name: 'Joist hangers',
          category: 'materials',
          amount: 30,
          quantity: 10,
          unitPrice: 3,
          vendor: 'Valley Lumber',
          purchasedOn: DateTime(2026, 6, 14),
        ),
      );
      expect(find.text('Joist hangers'), findsOneWidget);
      expect(_activeFlash, findsOneWidget);
      expect(_grow(t, 'Joist hangers'), lessThan(1));
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(_grow(t, 'Joist hangers'), 1);
    });

    testWidgets('a line that makes a new trip grows that trip in', (t) async {
      await _open(t, 'materials', materialsBudget);
      await _add(
        t,
        ExpenseDraft(
          name: 'Caulk',
          category: 'materials',
          amount: 9,
          quantity: 2,
          unitPrice: 4.5,
          vendor: 'Ace Supply',
          purchasedOn: DateTime(2026, 9, 2),
        ),
      );
      expect(find.text('Caulk'), findsOneWidget);
      expect(_grow(t, 'Caulk'), lessThan(1));
      expect(_activeFlash, findsOneWidget);
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(_grow(t, 'Caulk'), 1);
    });

    testWidgets('the add that flips plain to receipt flashes its line', (
      t,
    ) async {
      await _open(t, 'fixtures', bathBudget);
      expect(find.text(BudgetCopy.byTrip), findsNothing);
      await _add(
        t,
        ExpenseDraft(
          name: 'Shims',
          category: 'fixtures',
          amount: 12,
          quantity: 4,
          unitPrice: 3,
          purchasedOn: kToday,
        ),
      );
      expect(find.text(BudgetCopy.byTrip), findsOneWidget);
      expect(find.text('Shims'), findsOneWidget);
      expect(_activeFlash, findsOneWidget);
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(_grow(t, 'Shims'), 1);
    });
  });

  group('count copy', () {
    test('one line, one trip are singular', () {
      expect(BudgetCopy.tripMeta(1, false), '1 LINE · NO RECEIPT');
      expect(BudgetCopy.tripMeta(2, true), '2 LINES · RECEIPT SAVED');
      expect(
        BudgetCopy.receiptHead(1, 1, r'$5', r'$9'),
        r'1 LINE · 1 TRIP · $5 OF $9',
      );
      expect(
        BudgetCopy.receiptHead(3, 2, r'$5', r'$9'),
        r'3 LINES · 2 TRIPS · $5 OF $9',
      );
      expect(
        BudgetCopy.receiptHeadNoTrips(1, r'$5', r'$9'),
        r'1 LINE · $5 OF $9',
      );
      expect(
        BudgetCopy.leftLines(r'$1', 1, 1),
        r'$1 LEFT · 1 LINE ACROSS 1 TRIP',
      );
      expect(
        BudgetCopy.overLines(r'$1', 4, 2),
        r'$1 OVER · 4 LINES ACROSS 2 TRIPS',
      );
      expect(BudgetCopy.itemTotals('9', '9', 1), '9 TOTAL · 9 · 1 TRIP');
      expect(BudgetCopy.itemTotals('9', '9', 2), '9 TOTAL · 9 · 2 TRIPS');
      expect(
        BudgetCopy.searchHint(1),
        'Search 1 line — try “2×4” or “drywall”',
      );
      expect(
        BudgetCopy.searchHint(5),
        'Search 5 lines — try “2×4” or “drywall”',
      );
      expect(BudgetCopy.smallerItems(1), '1 smaller item');
      expect(BudgetCopy.smallerItems(3), '3 smaller items');
      expect(
        BudgetCopy.tripsWithReceipt(1, 1),
        '1 OF 1 STORE TRIP ON THIS PROJECT HAVE ONE',
      );
    });
  });
}
