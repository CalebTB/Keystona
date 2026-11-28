import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/budget_copy.dart';
import 'package:keystona/features/projects/budget_format.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart_data.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart_labels.dart';
import 'package:keystona/features/projects/widgets/budget/budget_chart_painter.dart';

import '../../../support/responsive_harness.dart';
import 'budget_harness.dart';

void main() {
  group('BudgetChartLabels.place', () {
    const bounds = Rect.fromLTWH(0, 0, 320, 196);
    const cap = Size(150, 12);
    const today = Size(40, 12);
    const tag = Size(44, 12);

    test('labels that are apart stay where they were', () {
      final r = BudgetChartLabels.place(
        bounds: bounds,
        obstacles: const [],
        gap: 4,
        labels: const [
          (size: today, topLeft: Offset(60, 0)),
          (size: cap, topLeft: Offset(170, 0)),
        ],
      );
      expect(r[0].topLeft, const Offset(60, 0));
      expect(r[1].topLeft, const Offset(170, 0));
    });

    test(
      'tag, TODAY and cap in the top right corner: all apart, in bounds',
      () {
        for (final width in [280.0, 320.0, 390.0, 430.0]) {
          final b = Rect.fromLTWH(0, 0, width, 196);
          final dot = Rect.fromCircle(
            center: Offset(width - 6, 18),
            radius: 14,
          );
          final r = BudgetChartLabels.place(
            bounds: b,
            obstacles: [dot],
            gap: 4,
            labels: [
              (size: tag, topLeft: Offset(width - 6 - 22, 0)),
              (size: today, topLeft: Offset(width - 40, 0)),
              (size: cap, topLeft: Offset(width - 150, 0)),
            ],
          );
          for (var i = 0; i < r.length; i++) {
            expect(b.contains(r[i].topLeft), isTrue);
            expect(r[i].right, lessThanOrEqualTo(width));
            expect(r[i].overlaps(dot), isFalse, reason: 'label $i vs dot');
            for (var j = i + 1; j < r.length; j++) {
              expect(r[i].overlaps(r[j]), isFalse, reason: '$i vs $j @ $width');
            }
          }
        }
      },
    );
  });

  group('the real chart: over budget, one large trip today, cap near top', () {
    // Guest bath: $9,568 of $9,500, one store trip today worth $7,428.
    BudgetChartData data() => BudgetChartData.overview(
      items: [
        testItem('Demo crew', 'labor', 2140, on: DateTime(2026, 9, 20)),
        testItem(
          'Vanity',
          'fixtures',
          4000,
          on: kToday,
          vendor: 'Brightway Home',
        ),
        testItem(
          'Tile',
          'materials',
          3428,
          on: kToday,
          vendor: 'Brightway Home',
        ),
      ],
      phases: const [],
      total: 9500,
      today: kToday,
      selectedCategory: null,
      tripDots: true,
      capText: BudgetCopy.capLabel(BudgetFormat.money(9500)),
      capWayUpText: BudgetCopy.capWayUp(BudgetFormat.money(9500)),
    );

    for (final viewport in activeViewports) {
      testWidgets('every top label is clear @ ${viewport.name}', (t) async {
        final chartData = data();
        expect(chartData.dots.any((d) => d.tag != null), isTrue);
        await pumpScreen(
          t,
          () => Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: BudgetChart(data: chartData, semanticLabel: 'chart'),
            ),
          ),
          viewport: viewport,
        );
        await t.pump();
        final painter = t
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(BudgetChart),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((p) => p.painter)
            .whereType<BudgetChartPainter>()
            .single;
        final bounds = Offset.zero & t.getSize(find.byType(BudgetChart));
        final labels = [
          painter.capLabelRect!,
          painter.todayLabelRect!,
          ...painter.tagLabelRects,
        ];
        expect(painter.tagLabelRects, isNotEmpty);
        for (var i = 0; i < labels.length; i++) {
          expect(labels[i].left, greaterThanOrEqualTo(bounds.left));
          expect(
            labels[i].right,
            lessThanOrEqualTo(bounds.right),
            reason: 'label $i is cut off at the right edge',
          );
          for (final dot in painter.dotRects) {
            expect(
              labels[i].overlaps(dot),
              isFalse,
              reason: 'label $i is covered by a dot',
            );
          }
          for (var j = i + 1; j < labels.length; j++) {
            expect(
              labels[i].overlaps(labels[j]),
              isFalse,
              reason: 'labels $i and $j overlap',
            );
          }
        }
      });
    }
  });
}
