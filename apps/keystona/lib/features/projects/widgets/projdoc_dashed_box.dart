
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';

/// A box with a dashed rounded outline ("Scan or upload something new").
class ProjdocDashedBox extends StatelessWidget {
  const ProjdocDashedBox({
    super.key,
    required this.child,
    this.color = AuroraColors.inkBorderStrong,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CustomPaint(
      foregroundPainter: _DashPainter(
        color: color,
        on: a.of(AuroraPeopleSizes.dashOn),
        off: a.of(AuroraPeopleSizes.dashOff),
        radius: AuroraRadius.xl.topLeft.x,
      ),
      child: child,
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({
    required this.color,
    required this.on,
    required this.off,
    required this.radius,
  });

  final Color color;
  final double on;
  final double off;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraBorders.regular;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + on).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += on + off;
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color || old.on != on || old.off != off || old.radius != radius;
}
