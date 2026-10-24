import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../budget_dash_path.dart';

/// A dashed horizontal rule between receipt blocks.
class BudgetDashedRule extends StatelessWidget {
  const BudgetDashedRule({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CustomPaint(
      size: const Size(double.infinity, AuroraBorders.regular),
      painter: _RulePainter(
        dash: a.of(AuroraBudgetSizes.receiptDash),
        gap: a.of(AuroraBudgetSizes.receiptDashGap),
      ),
    );
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({required this.dash, required this.gap});

  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    drawDashedPath(
      canvas,
      Path()
        ..moveTo(0, size.height / 2)
        ..lineTo(size.width, size.height / 2),
      Paint()
        ..color = AuroraColors.inkBorderStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = AuroraBorders.regular,
      dash: dash,
      gap: gap,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) => old.dash != dash || old.gap != gap;
}
