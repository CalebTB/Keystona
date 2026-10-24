import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_sizes.dart';

/// Draws a dashed outline over [child] (rounded rectangle or circle). Used for
/// the "Add a phase" field, a skipped phase mark and a disabled status option.
class PhaseDashedBorder extends StatelessWidget {
  const PhaseDashedBorder({
    super.key,
    required this.color,
    this.radius = AuroraRadius.lg,
    this.circle = false,
    this.child,
  });

  final Color color;
  final BorderRadius radius;
  final bool circle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedPainter(color: color, radius: radius, circle: circle),
      child: child,
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({
    required this.color,
    required this.radius,
    required this.circle,
  });

  final Color color;
  final BorderRadius radius;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = AuroraBorders.emphasis / 2;
    final rect = Rect.fromLTWH(inset, inset, size.width - 2 * inset, size.height - 2 * inset);
    final path = Path();
    if (circle) {
      path.addOval(rect);
    } else {
      path.addRRect(radius.toRRect(rect));
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraBorders.emphasis;
    for (final metric in path.computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        final end = (at + AuroraPhaseSizes.dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(at, end), paint);
        at += AuroraPhaseSizes.dashLength + AuroraPhaseSizes.dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color || old.radius != radius || old.circle != circle;
}
