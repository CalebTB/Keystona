import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_shell.dart';

/// Draws a dashed rounded border around [child] (the "EXAMPLE" card, the
/// "before photo" tile, a dashed prompt). Dash sizes are scaled by [scale].
class ProjectDashedBorder extends StatelessWidget {
  const ProjectDashedBorder({
    super.key,
    required this.child,
    required this.radius,
    required this.color,
    this.scale = 1,
    this.stroke = AuroraProjectSizes.dashedStroke,
  });

  final Widget child;
  final BorderRadius radius;
  final Color color;
  final double scale;
  final double stroke;

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _DashedPainter(
          radius: radius,
          color: color,
          dash: AuroraProjectSizes.dashLength * scale,
          gap: AuroraProjectSizes.dashGap * scale,
          stroke: stroke,
        ),
        child: child,
      );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({
    required this.radius,
    required this.color,
    required this.dash,
    required this.gap,
    required this.stroke,
  });

  final BorderRadius radius;
  final Color color;
  final double dash;
  final double gap;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(radius.toRRect(Offset.zero & size));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final PathMetric metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.radius != radius ||
      old.color != color ||
      old.dash != dash ||
      old.gap != gap ||
      old.stroke != stroke;
}
