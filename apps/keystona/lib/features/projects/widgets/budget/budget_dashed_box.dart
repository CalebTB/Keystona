import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import 'budget_dash_path.dart';

/// A rounded box with a dashed outline around [child] (the "+ Add an
/// expense" row and the smaller-items row).
class BudgetDashedBox extends StatelessWidget {
  const BudgetDashedBox({
    super.key,
    required this.child,
    this.padding,
    this.radius = AuroraRadius.xl,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(
        radius: radius,
        dash: a.of(AuroraBudgetSizes.receiptDash),
        gap: a.of(AuroraBudgetSizes.receiptDashGap),
        strokeWidth: AuroraBorders.regular,
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.radius,
    required this.dash,
    required this.gap,
    required this.strokeWidth,
  });

  final BorderRadius radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final path = Path()
      ..addRRect(
        radius.toRRect(
          Rect.fromLTWH(
            inset,
            inset,
            size.width - strokeWidth,
            size.height - strokeWidth,
          ),
        ),
      );
    final paint = Paint()
      ..color = AuroraColors.inkBorderStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    drawDashedPath(canvas, path, paint, dash: dash, gap: gap);
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.radius != radius ||
      old.dash != dash ||
      old.gap != gap ||
      old.strokeWidth != strokeWidth;
}
