import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/screens/budget_category_screen.dart';

import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

const TestViewport _tall = TestViewport('tall phone', Size(390, 2400));

bool _on(String text) => find.text(text).evaluate().isNotEmpty;

Future<void> _openCategory(WidgetTester t) async {
  await pumpScreen(
    t,
    () => const BudgetCategoryScreen(projectId: kProjectId, category: 'fixtures'),
    viewport: _tall,
    wrap: budgetScope(),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'the category total waits for the sheet to close before it grows (23)',
    (t) async {
      await _openCategory(t);
      expect(_on(r'$1,620'), isTrue);
      await t.tap(find.text('Add an expense'));
      await t.pumpAndSettle();
      expect(find.text('New expense.'), findsOneWidget);
      await t.tap(find.text('One total'));
      await t.pump();
      await t.enterText(find.byType(TextField).at(0), 'Tub');
      await t.enterText(find.byType(TextField).at(1), '7250');
      await t.pump();
      await t.tap(find.text('Save'));

      var grewUnderSheet = false;
      var sheetClosedAt = -1;
      var grewAt = -1;
      for (var ms = 0; ms < 3000; ms += 16) {
        await t.pump(const Duration(milliseconds: 16));
        final sheet = _on('New expense.');
        final grew = !_on(r'$1,620');
        if (sheet && grew) grewUnderSheet = true;
        if (!sheet && sheetClosedAt < 0) sheetClosedAt = ms;
        if (grew && grewAt < 0) grewAt = ms;
      }
      expect(
        grewUnderSheet,
        isFalse,
        reason: 'the total must not grow behind the closing sheet',
      );
      expect(sheetClosedAt, greaterThan(0));
      expect(grewAt, greaterThanOrEqualTo(sheetClosedAt));
      await t.pumpAndSettle();
      expect(_on(r'$1,620'), isFalse, reason: 'the total did grow');
      expect(find.textContaining(r'$8,870'), findsWidgets);
    },
  );
}
