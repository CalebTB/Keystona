import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../motion/arch/arch_geometry.dart';
import '../../motion/motion_loop.dart';
import '../../theme/aurora_arch.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';

/// A10: the empty arch (board EvEmpty). A dotted outline of the arch whose
/// dashes march along it, and a ghost keystone (coral, dashed) that bobs
/// above its seat, one loop every 2.4 s.
///
/// The loop pauses when the screen is hidden (a muted ticker does not tick)
/// and in Low Power Mode, and rests static under Reduce Motion: dashes at
/// rest and the keystone at its high position.
class AuroraEmptyArch extends StatefulWidget {
  const AuroraEmptyArch({super.key, this.size});

  /// Edge of the square, in logical px. Defaults to the board's 150 scaled
  /// by `context.aurora`.
  final double? size;

  @override
  State<AuroraEmptyArch> createState() => _AuroraEmptyArchState();
}

class _AuroraEmptyArchState extends State<AuroraEmptyArch>
    with SingleTickerProviderStateMixin, MotionLoopMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionControls.emptyLoop,
  );

  @override
  AnimationController get loopController => _controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge =
        widget.size ?? context.aurora.of(AuroraMotionControls.emptyArchSize);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(edge),
          painter: AuroraEmptyArchPainter(_controller),
        ),
      ),
    );
  }
}

/// Draws one frame of the empty arch from the loop's value (0 to 1).
class AuroraEmptyArchPainter extends CustomPainter {
  AuroraEmptyArchPainter(this.loop) : super(repaint: loop);

  final Animation<double> loop;

  /// The keystone's vertical offset (view-box units) at loop position [t].
  static double bobAt(double t) {
    final half = t < 0.5 ? t * 2 : (1 - t) * 2;
    final e = AuroraMotionControls.emptyBobCurve.transform(half);
    return AuroraMotionControls.emptyBobHigh +
        (AuroraMotionControls.emptyBobLow - AuroraMotionControls.emptyBobHigh) *
            e;
  }

  /// How far the dash pattern has marched (view-box units) at [t].
  static double dashPhaseAt(double t) => AuroraMotionControls.emptyDashStep * t;

  // Built once: the arch's outlines in view-box units, as measured contours.
  static final List<ui.PathMetric> _outline = _measure(<Path>[
    ?ArchGeometry.full.leftPier,
    ?ArchGeometry.full.rightPier,
    for (var i = 0; i < ArchGeometry.full.stoneCount; i++)
      if (i != ArchGeometry.full.keystoneIndex) ArchGeometry.full.stones[i],
  ]);
  static final List<ui.PathMetric> _keystone = _measure(<Path>[
    ArchGeometry.full.keystone,
  ]);

  static List<ui.PathMetric> _measure(List<Path> paths) => [
    for (final p in paths) ...p.computeMetrics(),
  ];

  static void _dashed(
    Canvas canvas,
    List<ui.PathMetric> contours,
    Paint paint,
    double phase,
  ) {
    const dash = AuroraMotionControls.emptyDash;
    const period = dash * 2;
    for (final m in contours) {
      var d = (phase % period) - period;
      while (d < m.length) {
        final a = d < 0 ? 0.0 : d;
        final b = d + dash > m.length ? m.length : d + dash;
        if (b > a) canvas.drawPath(m.extractPath(a, b), paint);
        d += period;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = loop.value;
    final scale = size.shortestSide / AuroraArch.viewBox;
    final phase = dashPhaseAt(t);
    canvas.save();
    canvas.scale(scale);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraMotionControls.emptyStroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.butt;
    _dashed(
      canvas,
      _outline,
      stroke..color = AuroraColors.inkCheckBorder,
      phase,
    );
    canvas.translate(0, bobAt(t));
    _dashed(canvas, _keystone, stroke..color = AuroraColors.coral, phase);
    canvas.restore();
  }

  @override
  bool shouldRepaint(AuroraEmptyArchPainter old) => old.loop != loop;
}
