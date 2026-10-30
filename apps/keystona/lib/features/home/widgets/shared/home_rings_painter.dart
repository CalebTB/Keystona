import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';

/// The three score rings on the coral hero: maintenance outside, documents in
/// the middle, emergency inside. Each ring is a track plus an arc swept to
/// its fraction (0..1), starting at twelve o'clock.
class HomeRingsPainter extends CustomPainter {
  const HomeRingsPainter({required this.fractions});

  /// Outer to inner: maint, docs, emerg.
  final List<double> fractions;

  static const double _startAngle = -math.pi / 2;
  static const double _full = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = d * AuroraHomeTabSizes.ringStrokeFraction;
    final radii = [
      d * AuroraHomeTabSizes.ringOuterFraction,
      d * AuroraHomeTabSizes.ringMiddleFraction,
      d * AuroraHomeTabSizes.ringInnerFraction,
    ];
    const colors = [
      AuroraColors.ringOuter,
      AuroraColors.ringMiddle,
      AuroraColors.ringInner,
    ];
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AuroraColors.onCoralTrack;
    for (var i = 0; i < radii.length; i++) {
      canvas.drawCircle(center, radii[i], track);
      final f = i < fractions.length ? fractions[i].clamp(0.0, 1.0) : 0.0;
      if (f <= 0) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radii[i]),
        _startAngle,
        _full * f,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(HomeRingsPainter old) => old.fractions != fractions;
}
