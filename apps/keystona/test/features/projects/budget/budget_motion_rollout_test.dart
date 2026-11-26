import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/widgets/aurora/aurora_flash.dart';
import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:keystona/core/widgets/aurora/aurora_swipe_delete.dart';
import 'package:keystona/features/projects/providers/budget_expense_draft.dart';
import 'package:keystona/features/projects/providers/project_budget_provider.dart';
import 'package:keystona/features/projects/screens/budget_category_screen.dart';
import 'package:keystona/features/projects/screens/project_budget_screen.dart';
import 'package:keystona/features/projects/widgets/budget_skeleton.dart';

import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

const TestViewport _tall = TestViewport('tall phone', Size(390, 2400));

/// Pumps [screen] and stops on the first frame (data still loading).
Future<void> _openLoading(
  WidgetTester tester,
  Widget screen,
  dynamic repo,
) async {
  debugMotionLoopsEnabled = false;
  await pumpScreen(
    tester,
    () => screen,
    viewport: _tall,
    wrap: budgetScope(budget: repo),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}



void main() {
  group('C10 skeleton to content', () {
    final screens = <String, Widget>{
      'overview': const ProjectBudgetScreen(projectId: kProjectId),
      'category': const BudgetCategoryScreen(
        projectId: kProjectId,
        category: 'fixtures',
      ),
    };
    for (final e in screens.entries) {
      testWidgets('${e.key}: skeleton first, then content at rest', (t) async {
        await _openLoading(t, e.value, bathBudget());
        expect(find.byType(BudgetSkeleton), findsOneWidget);
        expect(find.byType(AuroraSkeletonSwitcher), findsOneWidget);
        await _settle(t);
        expect(find.byType(BudgetSkeleton), findsNothing);
        for (final item in t.widgetList<AuroraRevealItem>(
          find.byType(AuroraRevealItem),
        )) {
          final opacity = find
              .descendant(
                of: find.byWidget(item),
                matching: find.byType(Opacity),
              )
              .first;
          expect(t.widget<Opacity>(opacity).opacity, 1);
        }
      });
    }
  });

  group('expenses list', () {
    Future<void> openFixtures(WidgetTester t, dynamic repo) async {
      await _openLoading(
        t,
        const BudgetCategoryScreen(projectId: kProjectId, category: 'fixtures'),
        repo,
      );
      await _settle(t);
    }

    testWidgets('B9: swipe deletes through the same path; Undo restores', (
      t,
    ) async {
      final repo = bathBudget();
      await openFixtures(t, repo);
      expect(find.byType(AuroraSwipeToDelete), findsNWidgets(3));
      await t.drag(find.text('Toilet'), const Offset(-320, 0));
      await _settle(t);
      expect(
        repo.itemRows.firstWhere((i) => i.name == 'Toilet').deletedAt,
        isNotNull,
      );
      expect(find.text('Toilet').hitTestable(), findsNothing);
      await t.tap(
        find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
      );
      await _settle(t);
      expect(
        repo.itemRows.firstWhere((i) => i.name == 'Toilet').deletedAt,
        isNull,
      );
      expect(find.text('Toilet').hitTestable(), findsOneWidget);
    });

    testWidgets('B4: a saved expense enters the list and flashes', (t) async {
      final repo = bathBudget();
      await openFixtures(t, repo);
      expect(
        find.byWidgetPredicate((w) => w is AuroraFlash && w.active),
        findsNothing,
      );
      final container = ProviderScope.containerOf(
        t.element(find.byType(BudgetCategoryScreen)),
      );
      await container
          .read(projectBudgetProvider(kProjectId).notifier)
          .addExpense(
            ExpenseDraft(
              name: 'Towel bar',
              category: 'fixtures',
              amount: 40,
              purchasedOn: kToday,
            ),
          );
      await t.pump();
      await t.pump();
      expect(find.text('Towel bar'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is AuroraFlash && w.active),
        findsOneWidget,
      );
      await _settle(t);
    });
  });
}
