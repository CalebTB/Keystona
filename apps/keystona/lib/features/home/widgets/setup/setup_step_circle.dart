import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import 'setup_step_state.dart';

/// The circle before a step: a check when done, a number (coral when it is
/// the step to do now) or a cobalt progress ring when partly done.
///
/// [guide] selects the checklist card look (lime check, numbers); the day-one
/// look is an olive check and empty rings. [progress] is the arc of a partly
/// done ring (0..1).
class SetupStepCircle extends StatelessWidget {
  const SetupStepCircle({
    super.key,
    required this.state,
    required this.number,
    this.guide = false,
    this.progress = 0.5,
  });

  final SetupStepState state;
  final int number;
  final bool guide;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(
      guide ? AuroraSetupSizes.circleGuide : AuroraSetupSizes.circleDay,
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: switch (state) {
          SetupStepState.partial => CustomPaint(
            painter: _ProgressRingPainter(progress: progress),
          ),
          SetupStepState.done => _filled(a, size),
          _ => _ring(a),
        },
      ),
    );
  }

  Widget _filled(AuroraScale a, double size) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: guide ? AuroraColors.lime : AuroraColors.olive,
        border: Border.all(
          color: AuroraColors.olive,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Icon(
        Icons.check_rounded,
        size: a.of(
          guide
              ? AuroraSetupSizes.checkGlyphGuide
              : AuroraSetupSizes.checkGlyphDay,
        ),
        color: guide ? AuroraColors.olive : AuroraColors.lime,
      ),
    );
  }

  Widget _ring(AuroraScale a) {
    final now = state == SetupStepState.now;
    final color = now
        ? (guide ? AuroraColors.coral : AuroraColors.cobalt)
        : AuroraColors.inkCheckBorder;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: AuroraBorders.emphasis),
      ),
      child: guide
          ? Center(
              child: Text(
                '$number',
                style: AuroraSetupType.circleNumber.copyWith(
                  color: now ? AuroraColors.coral : AuroraColors.ink,
                ),
              ),
            )
          : null,
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke =
        AuroraSetupSizes.circleRingStroke *
        size.shortestSide /
        AuroraSetupSizes.circleGuide;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      paint..color = AuroraColors.inkTrackOff,
    );
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      paint..color = AuroraColors.cobalt,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) => old.progress != progress;
}
