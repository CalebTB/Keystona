import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';

/// A box with a dashed outline (the kit's "add" rows and the pending half of
/// a pair).
class PhotoDashedBox extends StatelessWidget {
  const PhotoDashedBox({
    super.key,
    required this.child,
    required this.radius,
    this.color = AuroraPhotosColors.dashed,
    this.width = AuroraBorders.emphasis,
  });

  final Widget child;
  final BorderRadius radius;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CustomPaint(
      foregroundPainter: _DashedPainter(
        radius: radius,
        color: color,
        width: width,
        dash: a.of(AuroraPhotosSizes.dashLength),
        gap: a.of(AuroraPhotosSizes.dashGap),
      ),
      child: child,
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({
    required this.radius,
    required this.color,
    required this.width,
    required this.dash,
    required this.gap,
  });

  final BorderRadius radius;
  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final path = Path()..addRRect(radius.toRRect(rect));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final PathMetric m in path.computeMetrics()) {
      var at = 0.0;
      while (at < m.length) {
        canvas.drawPath(m.extractPath(at, at + dash), paint);
        at += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color ||
      old.width != width ||
      old.dash != dash ||
      old.gap != gap ||
      old.radius != radius;
}
