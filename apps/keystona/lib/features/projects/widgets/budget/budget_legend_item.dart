import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// The swatch of a legend entry.
enum BudgetLegendMark { solid, dashed, dot }

/// One legend entry: a swatch (line, dashed line or dot) and a label.
class BudgetLegendItem extends StatelessWidget {
  const BudgetLegendItem({
    super.key,
    required this.label,
    required this.mark,
    required this.color,
  });

  final String label;
  final BudgetLegendMark mark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _swatch(a),
        SizedBox(width: a.of(AuroraSpacing.space2)),
        Flexible(child: Text(label, style: AuroraType.meta)),
      ],
    );
  }

  Widget _swatch(AuroraScale a) {
    final stroke = a.of(AuroraBudgetSizes.planStroke);
    final dash = a.of(AuroraBudgetSizes.planDash);
    final gap = a.of(AuroraBudgetSizes.planDashGap);
    switch (mark) {
      case BudgetLegendMark.dot:
        final d = a.of(AuroraBudgetSizes.dotSelected) * 2;
        return Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AuroraRadius.full,
          ),
        );
      case BudgetLegendMark.solid:
        return Container(width: dash * 2 + gap, height: stroke, color: color);
      case BudgetLegendMark.dashed:
        return SizedBox(
          width: dash * 2 + gap,
          height: stroke,
          child: Row(
            children: [
              Container(width: dash, height: stroke, color: color),
              SizedBox(width: gap),
              Container(width: dash, height: stroke, color: color),
            ],
          ),
        );
    }
  }
}
