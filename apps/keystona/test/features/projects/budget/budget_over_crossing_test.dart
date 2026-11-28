import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/features/projects/models/project_budget_summary.dart';
import 'package:keystona/features/projects/widgets/budget/budget_hero.dart';
import 'package:keystona/features/projects/widgets/budget/budget_tone_pill.dart';

import '../../../support/motion_harness.dart';

/// $2,318 -> $9,568 of $9,500: the count passes the budget near its end.
Widget _hero({required bool added}) => BudgetHero(
  amount: added ? r'$9,568' : r'$2,318',
  spent: added ? 9568 : 2318,
  total: 9500,
  ofLabel: r'of $9,500',
  fraction: added ? 1.0 : 2318 / 9500,
  tone: added ? BudgetTone.over : BudgetTone.onTrack,
  meta: added ? r'$68 OVER · $0 NOT PAID' : r'$7,182 LEFT · $0 NOT PAID',
  chip: added
      ? const BudgetTonePill(label: 'OVER BUDGET', tone: BudgetTone.over)
      : null,
);

Color _amountColor(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text)).style!.color!;

void main() {
  group(
    'C2: the over-budget look appears when the count crosses the budget',
    () {
      testWidgets('mid-count: no coral, no chip, still "LEFT"', (t) async {
        await t.pumpWidget(motionApp(_hero(added: false)));
        await t.pumpWidget(motionApp(_hero(added: true)));
        await t.pump(const Duration(milliseconds: 150));

        // The number is counting up but has not reached the budget.
        final mid = find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').startsWith(r'$') &&
              (w.data ?? '') != r'$9,568' &&
              (w.data ?? '') != r'$2,318' &&
              !(w.data ?? '').contains('LEFT') &&
              !(w.data ?? '').contains('OVER'),
        );
        expect(mid, findsOneWidget, reason: 'the total is mid-count');
        final counted = int.parse(
          (t.widget<Text>(mid).data!).replaceAll(RegExp('[^0-9]'), ''),
        );
        expect(counted, inInclusiveRange(2319, 9499));
        expect(
          t.widget<Text>(mid).style!.color,
          isNot(AuroraColors.coralDeep),
          reason: 'the number turns coral only once it is over',
        );
        expect(find.text('OVER BUDGET'), findsNothing);
        expect(find.textContaining('LEFT'), findsOneWidget);
        expect(find.textContaining(r'$68 OVER'), findsNothing);
        await t.pumpAndSettle();
      });

      testWidgets('after the crossing: coral number, chip popped in, "OVER"', (
        t,
      ) async {
        await t.pumpWidget(motionApp(_hero(added: false)));
        await t.pumpWidget(motionApp(_hero(added: true)));
        await t.pump(const Duration(milliseconds: 150));
        expect(find.text('OVER BUDGET'), findsNothing);
        // Walk the frames to the crossing: the chip must arrive small (pop).
        double? firstScale;
        for (var i = 0; i < 60 && firstScale == null; i++) {
          await t.pump(const Duration(milliseconds: 8));
          if (find.text('OVER BUDGET').evaluate().isNotEmpty) {
            final scale = find.ancestor(
              of: find.text('OVER BUDGET'),
              matching: find.byType(Transform),
            );
            firstScale = t.widget<Transform>(scale.first).transform.storage[0];
          }
        }
        expect(
          firstScale,
          isNotNull,
          reason: 'the chip appears at the crossing',
        );
        expect(
          firstScale,
          lessThan(1),
          reason: 'and pops in from a smaller size',
        );
        await t.pumpAndSettle();
        expect(find.text('OVER BUDGET'), findsOneWidget);
        expect(find.textContaining(r'$68 OVER'), findsOneWidget);
        expect(find.textContaining('LEFT'), findsNothing);
        expect(_amountColor(t, r'$9,568'), AuroraColors.coralDeep);
      });

      testWidgets('Reduce Motion: the over look is there at once', (t) async {
        await t.pumpWidget(motionApp(_hero(added: false), reduceMotion: true));
        await t.pumpWidget(motionApp(_hero(added: true), reduceMotion: true));
        await t.pump();
        expect(find.text(r'$9,568'), findsOneWidget);
        expect(find.text('OVER BUDGET'), findsOneWidget);
        expect(find.textContaining(r'$68 OVER'), findsOneWidget);
      });
    },
  );
}
