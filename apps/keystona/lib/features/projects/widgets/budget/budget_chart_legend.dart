import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import 'budget_legend_item.dart';

/// Row of legend entries; wraps on narrow screens.
class BudgetChartLegend extends StatelessWidget {
  const BudgetChartLegend({super.key, required this.items});

  final List<BudgetLegendItem> items;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Wrap(
      spacing: a.of(AuroraSpacing.space7),
      runSpacing: a.of(AuroraSpacing.space2),
      children: items,
    );
  }
}
