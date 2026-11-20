import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';

/// A progress ring with the percent inside. Colours and sizes come from the
/// caller (olive on paper in the builder, lime on ink on the Home profile).
class ReportRecordRing extends StatelessWidget {
  const ReportRecordRing({
    super.key,
    required this.percent,
    required this.size,
    required this.stroke,
    required this.track,
    required this.progress,
    required this.labelStyle,
  });

  final int percent;

  /// Token values; scaled here.
  final double size;
  final double stroke;
  final Color track;
  final Color progress;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(size);
    return Semantics(
      label: '$percent%',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: CustomPaint(
            painter: _RingPainter(
              fraction: (percent / 100).clamp(0.0, 1.0),
              stroke: a.of(stroke),
              track: track,
              progress: progress,
            ),
            child: Center(child: Text('$percent%', style: labelStyle)),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.stroke,
    required this.track,
    required this.progress,
  });

  final double fraction;
  final double stroke;
  final Color track;
  final Color progress;

  @override
  void paint(Canvas canvas, Size size) {
    final arc = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(arc, 0, 2 * math.pi, false, paint);
    paint.color = progress;
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fraction, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.stroke != stroke ||
      old.track != track ||
      old.progress != progress;
}
