import 'dart:ui';

/// Draws [source] as dashes: [dash] long, [gap] apart.
void drawDashedPath(
  Canvas canvas,
  Path source,
  Paint paint, {
  required double dash,
  required double gap,
}) {
  for (final metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = distance + dash;
      canvas.drawPath(
        metric.extractPath(distance, end > metric.length ? metric.length : end),
        paint,
      );
      distance = end + gap;
    }
  }
}
