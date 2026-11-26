import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project_budget_summary.dart';
import 'package:keystona/features/projects/providers/budget_data.dart';
import 'package:keystona/features/projects/widgets/budget/budget_category_model.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart_data.dart';
import 'package:keystona/features/projects/widgets/budget/budget_overview_model.dart';
import 'package:keystona/features/projects/widgets/budget/expense/budget_expense_fields.dart';
import 'package:keystona/features/projects/widgets/budget/receipt/budget_receipt_model.dart';

import 'budget_harness.dart';

Future<BudgetData> _bath({bool phases = true}) async {
  final repo = bathBudget();
  return BudgetData(
    project: testProject(),
    items: await repo.items(kProjectId),
    categories: await repo.categories(kProjectId),
    trips: const [],
    phases: phases ? bathPhases() : const [],
  );
}

void main() {
  group('overview model (kit BudgetTimeline)', () {
    test('total, left, not paid and the over chip', () async {
      final m = BudgetOverviewModel.from(await _bath(), today: kToday);
      expect(m.amount, r'$8,420');
      expect(m.ofLabel, r'of $14,500');
      expect(m.meta, r'$6,080 LEFT · $520 NOT PAID YET');
      expect(m.chipLabel, r'FIXTURES $620 OVER');
      expect(m.chipTone, BudgetTone.over);
      expect(m.tone, BudgetTone.onTrack);
      expect(m.tripMode, isFalse);
      expect(m.selectedCategory, 'fixtures');
    });

    test('ahead of the plan is computed, not invented', () async {
      final m = BudgetOverviewModel.from(await _bath(), today: kToday);
      // Plan on Oct 5: $1,200 + 7/25 of $6,000 = $2,880; spent $8,420.
      expect(m.noteText, r'$5,540 ahead of the plan.');
      expect(m.noteAhead, isTrue);
      final none = BudgetOverviewModel.from(
        await _bath(phases: false),
        today: kToday,
      );
      expect(none.noteText, isNull);
    });

    test('every category on budget when nothing is over', () async {
      final repo = bathBudget();
      final items = (await repo.items(kProjectId))
          .where((i) => i.category != 'fixtures')
          .toList();
      final data = BudgetData(
        project: testProject(),
        items: items,
        categories: await repo.categories(kProjectId),
        trips: const [],
        phases: const [],
      );
      final m = BudgetOverviewModel.from(data, today: kToday);
      expect(m.chipLabel, 'EVERY CATEGORY ON BUDGET');
      expect(m.chipTone, BudgetTone.saved);
    });

    test('a category with quantity lines makes it a trip chart', () async {
      final repo = materialsBudget();
      final data = BudgetData(
        project: testProject(budget: 18000),
        items: await repo.items(kProjectId),
        categories: await repo.categories(kProjectId),
        trips: await repo.trips(kProjectId),
        phases: const [],
      );
      final m = BudgetOverviewModel.from(data, today: kToday);
      expect(m.tripMode, isTrue);
      expect(m.meta, contains('LINES ACROSS 2 TRIPS'));
      // The cap is far above the data, so it is pinned to the top.
      expect(m.chart.capOffScale, isTrue);
      expect(m.chart.capLabel, contains('WAY UP'));
    });
  });

  group('chart data', () {
    test('overview: stepped spend, plan, grid and coral dots for the category',
        () async {
      final m = BudgetOverviewModel.from(await _bath(), today: kToday);
      final c = m.chart;
      expect(c.spend.last.amount, 8420);
      expect(c.plan, isNotEmpty);
      expect(c.cap, 14500);
      expect(c.gridValues, [5000, 10000]);
      expect(BudgetChartData.gridLabel(5000), r'$5K');
      final coral = c.dots.where((d) => d.radius > 3).toList();
      expect(coral, hasLength(3)); // the three fixtures purchases
      expect(c.phases.map((p) => p.name), ['Demo', 'Tile & fixtures']);
      expect(c.fractionOf(c.today), inInclusiveRange(0, 1));
    });

    test('category chart: hollow dots for unpaid lines, coral line when over',
        () async {
      final m = BudgetCategoryModel.from(await _bath(), 'fixtures', today: kToday);
      expect(m.chart.spendColor.toARGB32(), 0xFFFF3B62);
      final hollow = m.chart.dots.where((d) => d.hollowStroke != null);
      expect(hollow, hasLength(1));
      expect(m.chart.cap, 1000);
      expect(m.chartNote, r'WENT OVER ON OCT 1 — TOILET');
    });
  });

  group('category model', () {
    test('fixtures: over pill, meta, cover offer from contingency', () async {
      final m = BudgetCategoryModel.from(await _bath(), 'fixtures', today: kToday);
      expect(m.chipLabel, r'$620 OVER');
      expect(m.meta, r'3 PURCHASES · $420 NOT PAID YET');
      expect(m.items.first.name, 'Shower trim kit'); // newest first
      expect(m.receiptMode, isFalse);
      expect(m.cover!.amount, 620);
      expect(m.cover!.title, r'Fixtures is $620 over.');
      expect(m.cover!.body, r'Contingency still has $1,500 untouched.');
      expect(m.cover!.button, r'Cover $620 from contingency');
    });

    test('contingency is a safety net with its own empty words', () async {
      final m =
          BudgetCategoryModel.from(await _bath(), 'contingency', today: kToday);
      expect(m.chipLabel, 'SAFETY NET');
      expect(m.meta, 'NOTHING SPENT YET');
      expect(m.emptyText, startsWith('Nothing spent'));
      expect(m.cover, isNull);
    });

    test('permits at 84% is amber with what is left', () async {
      final m = BudgetCategoryModel.from(await _bath(), 'permits', today: kToday);
      expect(m.tone, BudgetTone.watch);
      expect(m.chipLabel, r'$80 LEFT');
      expect(m.meta, '2 PURCHASES · ALL PAID');
    });
  });

  group('receipt model (kit BudgetScale)', () {
    Future<BudgetReceiptModel> model({String query = '', bool all = false}) async {
      final repo = materialsBudget();
      return BudgetReceiptModel.from(
        items: await repo.items(kProjectId, category: 'materials'),
        allTrips: await repo.trips(kProjectId),
        budget: 6500,
        query: query,
        showAllItems: all,
        topItems: 8,
      );
    }

    test('by trip: newest first, receipt state in the meta', () async {
      final m = await model();
      expect(m.trips.map((t) => t.group.date), [
        DateTime(2026, 6, 21),
        DateTime(2026, 6, 14),
      ]);
      expect(m.trips.first.meta, '3 LINES · NO RECEIPT');
      expect(m.trips.last.meta, '2 LINES · RECEIPT SAVED');
      expect(m.tripCount, 2);
    });

    test('by item: the same stud across trips is one line', () async {
      final m = await model();
      final stud = m.itemRows.firstWhere((r) => r.group.key.contains('stud'));
      expect(stud.group.total, 530.72);
      expect(stud.merged, isTrue);
      expect(stud.qtyText, '124 TOTAL · 100 + 30 − 6 · 2 TRIPS');
      expect(stud.barFraction, 1); // the biggest item
    });

    test('totals: subtotal, returns and what is left', () async {
      final m = await model();
      expect(m.totals.subtotal, 714.84);
      expect(m.totals.returns, -25.68);
      expect(m.spent, 689.16);
      expect(m.leftOfBudget, 5810.84);
    });

    test('search narrows lines and the totals, not the budget left', () async {
      final m = await model(query: 'drywall');
      expect(m.shown.map((i) => i.name), ['Drywall screws, 5 lb']);
      expect(m.searching, isTrue);
      expect(m.totals.subtotal, 79.44);
      expect(m.leftOfBudget, 5810.84);
      expect(m.shownTrips.single.meta, contains('1 MATCH'));
      expect(m.trips.length, greaterThan(1)); // C9: the rest stay built
      expect(m.trips.where((t) => !t.visible), isNotEmpty);
      final none = await model(query: 'zzz');
      expect(none.noMatch, isTrue);
    });

    test('line words: returns and flat fees', () async {
      final repo = materialsBudget();
      final items = await repo.items(kProjectId);
      expect(
        BudgetReceiptModel.lineQty(items.firstWhere((i) => i.isReturn)),
        r'RETURNED 6 @ $4.28',
      );
      expect(
        BudgetReceiptModel.lineQty(items.firstWhere((i) => i.isFee)),
        'FLAT FEE',
      );
    });
  });

  group('expense fields', () {
    BudgetExpenseFields fresh() =>
        BudgetExpenseFields(category: 'materials', date: kToday);

    test('quantity x price gives the total; it needs a name and money', () {
      final f = fresh()
        ..name = '2×4×8′ stud'
        ..qty = '100'
        ..price = '4.28';
      expect(f.rawAmount, 428);
      expect(f.signedTotal, 428);
      expect(f.isValid, isTrue);
      expect(f.math, r'100 × $4.28');
      expect((fresh()..price = '4.28').isValid, isFalse);
      expect((fresh()..name = 'x').isValid, isFalse);
    });

    test('a return is negative and one total ignores quantity', () {
      final f = fresh()
        ..name = 'Returned studs'
        ..mode = CostMode.total
        ..amount = '25.68'
        ..isReturn = true;
      expect(f.signedTotal, -25.68);
      final d = f.toDraft();
      expect(d.quantity, isNull);
      expect(d.isReturn, isTrue);
      expect(d.toUpdate()['actual_cost'], -25.68);
    });

    test('stepper stops at zero', () {
      final f = fresh()..qty = '1';
      f.stepQuantity(-1);
      f.stepQuantity(-1);
      expect(f.qty, '0');
    });

    test('effect: puts a category over, gives money back, no budget', () async {
      final data = await _bath();
      final fixtures = data.line('fixtures');
      final over = (fresh()
            ..category = 'fixtures'
            ..name = 'Faucet'
            ..mode = CostMode.total
            ..amount = '100')
          .effect(fixtures);
      expect(over.note, r'PUTS FIXTURES $720.00 OVER BUDGET');
      expect(over.tone, BudgetTone.over);
      final back = (fresh()
            ..category = 'labor'
            ..name = 'Refund'
            ..mode = CostMode.total
            ..amount = '200'
            ..isReturn = true)
          .effect(data.line('labor'));
      expect(back.note, r'GIVES $200.00 BACK TO LABOR');
      expect(back.after, 4000);
      final other = (fresh()
            ..category = 'other'
            ..name = 'x'
            ..mode = CostMode.total
            ..amount = '5')
          .effect(null);
      expect(other.note, 'NO BUDGET SET FOR OTHER');
    });

    test('editing takes the old money out first', () async {
      final data = await _bath();
      final toilet = data.items.firstWhere((i) => i.name == 'Toilet');
      final f = BudgetExpenseFields.fromItem(toilet);
      expect(f.mode, CostMode.total);
      expect(f.amount, '310');
      final e = f.effect(data.line('fixtures'), editing: toilet);
      expect(e.before, 1310);
      expect(e.after, 1620);
    });

    test('fromItem keeps quantity and price', () async {
      final item = (await materialsBudget().items(kProjectId))
          .firstWhere((i) => i.quantity == 100);
      final f = BudgetExpenseFields.fromItem(item);
      expect(f.mode, CostMode.quantity);
      expect(f.qty, '100');
      expect(f.price, '4.28');
      expect(f.unit, 'each');
    });
  });
}
