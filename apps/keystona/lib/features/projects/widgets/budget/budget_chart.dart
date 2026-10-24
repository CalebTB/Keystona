import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import 'budget_chart_data.dart';
import 'budget_chart_painter.dart';

/// The budget chart at the full width available. Fixed-proportion token
/// height (scaled), so it never overflows; the plot adapts to the width.
class BudgetChart extends StatelessWidget {
  const BudgetChart({
    super.key,
    required this.data,
    required this.semanticLabel,
    this.compact = false,
  });

  final BudgetChartData data;
  final String semanticLabel;

  /// The shorter category chart.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final height = a.of(
      compact
          ? AuroraBudgetSizes.chartHeightCategory
          : AuroraBudgetSizes.chartHeight,
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(double.infinity, height),
            painter: BudgetChartPainter(data: data, scale: a.factor),
          ),
        ),
      ),
    );
  }
}
