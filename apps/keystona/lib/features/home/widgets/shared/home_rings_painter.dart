import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_motion.dart';

/// The three score rings on the coral hero: maintenance outside, documents in
/// the middle, emergency inside. Each ring is a track plus an arc swept to
/// its fraction (0..1), starting at twelve o'clock.
///
/// Motion (A11) is read from the listenables the painter repaints on, so only
/// the rings repaint per frame: [dim] (0..1, how far the Maintenance ring is
/// dimmed), [lift] (0..1, the lift of the rings in [lifted]) and [ripple]
/// (0..1 progress of the ripple, 0 = none).
class HomeRingsPainter extends CustomPainter {
  HomeRingsPainter({
    required this.fractions,
    this.dim,
    this.lift,
    this.ripple,
    this.lifted = const [false, false, false],
    this.liftPx = 0,
  }) : super(repaint: Listenable.merge([?dim, ?lift, ?ripple]));

  /// Outer to inner: maint, docs, emerg.
  final List<double> fractions;
  final Animation<double>? dim;
  final Animation<double>? lift;
  final Animation<double>? ripple;

  /// Rings whose pillar just went up.
  final List<bool> lifted;

  /// Scaled lift distance in logical pixels.
  final double liftPx;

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
    final dimValue = dim?.value ?? 0.0;
    final liftValue = lift?.value ?? 0.0;
    for (var i = 0; i < radii.length; i++) {
      final isLifted = i < lifted.length && lifted[i];
      var opacity = 1.0;
      if (i == 0) {
        opacity = 1 - dimValue * (1 - AuroraMotionHomeHero.dimOpacity);
      }
      if (isLifted) opacity += (1 - opacity) * liftValue;
      final dy = isLifted ? -liftPx * liftValue : 0.0;
      final c = center.translate(0, dy);
      final track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AuroraColors.onCoralTrack.withValues(
          alpha: AuroraColors.onCoralTrack.a * opacity,
        );
      canvas.drawCircle(c, radii[i], track);
      final f = i < fractions.length ? fractions[i].clamp(0.0, 1.0) : 0.0;
      if (f <= 0) continue;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: radii[i]),
        _startAngle,
        _full * f,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i].withValues(alpha: colors[i].a * opacity),
      );
    }
    final r = ripple?.value ?? 0.0;
    if (r > 0 && r < 1) {
      final eased = AuroraMotionHomeHero.rippleCurve.transform(r);
      final scale =
          AuroraMotionHomeHero.rippleScaleFrom +
          (AuroraMotionHomeHero.rippleScaleTo -
                  AuroraMotionHomeHero.rippleScaleFrom) *
              eased;
      final peak = AuroraMotionHomeHero.ripplePeakAt;
      final alpha = r < peak
          ? AuroraMotionHomeHero.ripplePeak * (r / peak)
          : AuroraMotionHomeHero.ripplePeak * (1 - eased);
      canvas.drawCircle(
        center,
        radii[0] * scale,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = d * AuroraMotionHomeHero.rippleStrokeFraction
          ..color = AuroraColors.ringOuter.withValues(
            alpha: alpha.clamp(0.0, 1.0),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(HomeRingsPainter old) =>
      old.fractions != fractions ||
      old.lifted != lifted ||
      old.liftPx != liftPx ||
      old.dim != dim ||
      old.lift != lift ||
      old.ripple != ripple;
}
