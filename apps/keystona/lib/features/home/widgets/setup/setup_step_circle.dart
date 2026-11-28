import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_audit_setup.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../services/setup_play_service.dart';
import 'setup_step_state.dart';

/// The circle before a step: a check when done, a number (coral when it is
/// the step to do now) or a cobalt progress ring when partly done.
///
/// [guide] selects the checklist card look (lime check, numbers); the day-one
/// look is an olive check and empty rings. [progress] is the arc of a partly
/// done ring (0..1).
///
/// [play] is the motion to play for this circle: its check pops when it is
/// done, its ring fills from the play's old fraction when it is partly done.
/// Without a play the circle just shows its end state.
class SetupStepCircle extends StatefulWidget {
  const SetupStepCircle({
    super.key,
    required this.state,
    required this.number,
    this.guide = false,
    this.progress = 0.5,
    this.play,
  });

  final SetupStepState state;
  final int number;
  final bool guide;
  final double progress;
  final SetupPlay? play;

  @override
  State<SetupStepCircle> createState() => _SetupStepCircleState();
}

class _SetupStepCircleState extends State<SetupStepCircle>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final AnimationController _fill;
  late final Animation<double> _fillCurve;
  double _fillFrom = 0;
  bool _started = false;

  SetupStepState get state => widget.state;
  bool get guide => widget.guide;
  int get number => widget.number;
  double get progress => widget.progress;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AuroraMotionSetup.check,
      value: 1,
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: AuroraMotionSetup.checkCurve);
    _scale = Tween(
      begin: AuroraMotionSetup.checkFromScale,
      end: AuroraMotionSetup.checkToScale,
    ).animate(_fade);
    _fill = AnimationController(
      vsync: this,
      duration: AuroraAuditSetup.ringFill,
      value: 1,
    );
    _fillCurve = CurvedAnimation(
      parent: _fill,
      curve: AuroraAuditSetup.ringCurve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(SetupStepCircle old) {
    super.didUpdateWidget(old);
    if (!identical(old.play, widget.play)) _play();
  }

  /// Plays the motion of a new [SetupPlay]: pop the check, fill the ring.
  void _play() {
    final play = widget.play;
    if (play == null || !AuroraMotion.of(context).animates()) return;
    switch (state) {
      case SetupStepState.done:
        _ctrl.forward(from: 0);
      case SetupStepState.partial:
        _fillFrom = play.fromFraction;
        _fill.forward(from: 0);
      case SetupStepState.now || SetupStepState.pending:
        break;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _fill.dispose();
    super.dispose();
  }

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
          SetupStepState.partial => AnimatedBuilder(
            animation: _fillCurve,
            builder: (context, _) => CustomPaint(
              painter: _ProgressRingPainter(
                progress: _fillFrom + (progress - _fillFrom) * _fillCurve.value,
              ),
            ),
          ),
          SetupStepState.done => _pop(_filled(a, size)),
          _ => _ring(a),
        },
      ),
    );
  }

  Widget _pop(Widget child) => FadeTransition(
    opacity: _fade,
    child: ScaleTransition(scale: _scale, child: child),
  );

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
