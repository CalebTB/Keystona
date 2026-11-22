import 'package:flutter/material.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import 'health_pip.dart';

/// Where the C1 check-off is: the check circle's pop and the title strike.
class CompletionProgress {
  const CompletionProgress({
    required this.active,
    required this.check,
    required this.strike,
  });

  static const CompletionProgress idle = CompletionProgress(
    active: false,
    check: 0,
    strike: 0,
  );

  /// True from the tap until the item is gone.
  final bool active;

  /// Scale of the check (overshoots 1 on the overshoot curve).
  final double check;

  /// 0..1 of the title strike.
  final double strike;
}

/// C1 "Home Health goes up" over [builder]'s content, when [completing]
/// turns true:
///
/// 1. the check pops and the title strikes (success haptic),
/// 2. [onLaunch] fires as the lime pip leaves (the caller starts the write
///    here) and the pip arcs into the Health card, if one is on screen (the
///    card's odometer rolls when the server's score arrives, not here),
/// 3. the row folds away (350 ms), then [onCompleted] is called.
///
/// The fold waits while [holdFold] is true (the write is still in flight).
/// Setting [completing] back to false (a failed write) brings the content
/// back. With Reduce Motion there is no pip and no motion: the end state
/// shows and [onLaunch] / [onCompleted] fire at once.
class CompletionCollapse extends StatefulWidget {
  const CompletionCollapse({
    super.key,
    required this.completing,
    required this.onCompleted,
    required this.builder,
    this.onLaunch,
    this.holdFold = false,
    this.flyPip = false,
  });

  /// Flies the pip to the Health card (the Home hero). Off on the Tasks tab,
  /// where the check, strike and fold play without it.
  final bool flyPip;

  final bool completing;
  final VoidCallback onCompleted;
  final VoidCallback? onLaunch;
  final bool holdFold;
  final Widget Function(BuildContext context, CompletionProgress progress)
  builder;

  @override
  State<CompletionCollapse> createState() => _CompletionCollapseState();
}

class _CompletionCollapseState extends State<CompletionCollapse>
    with TickerProviderStateMixin {
  late final AnimationController _lead;
  late final AnimationController _fold;

  bool _launched = false;
  bool _leadDone = false;
  bool _jumped = false;
  bool _pip = false;
  Duration _leadLength = AuroraMotionTasks.foldDelay;

  @override
  void initState() {
    super.initState();
    _lead = AnimationController(vsync: this)
      ..addListener(_onTick)
      ..addStatusListener(_onLeadStatus);
    _fold = AnimationController(vsync: this, duration: AuroraMotionTasks.fold)
      ..addStatusListener(_onFoldStatus);
    if (widget.completing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _start() {
    if (!mounted || !widget.completing) return;
    AuroraHaptics.success(context);
    final animates = AuroraMotion.of(context).animates();
    if (!animates) {
      _jumped = true;
      _launch();
      _leadDone = true;
      setState(() {});
      _tryFold();
      return;
    }
    _pip = widget.flyPip && HealthPipTarget.rect() != null;
    _leadLength = _pip
        ? AuroraMotionTasks.foldDelayWithPip
        : AuroraMotionTasks.foldDelay;
    _lead.duration = _leadLength;
    _lead.forward(from: 0);
  }

  void _launch() {
    if (_launched) return;
    _launched = true;
    if (_pip) {
      final box = context.findRenderObject();
      if (box is RenderBox && box.attached) {
        final a = context.aurora;
        final origin = box.localToGlobal(
          Offset(
            box.size.width * AuroraMotionTasks.pipOriginX,
            box.size.height - a.of(AuroraMotionTasks.pipOriginFromBottom),
          ),
        );
        HealthPip.fly(context, origin);
      }
    }
    widget.onLaunch?.call();
  }

  void _onTick() {
    if (_launched || !_pip) return;
    final at = AuroraMotionTasks.pipDelay.inMilliseconds;
    if (_lead.value * _leadLength.inMilliseconds >= at) _launch();
  }

  void _onLeadStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _launch();
    _leadDone = true;
    _tryFold();
  }

  void _tryFold() {
    if (!mounted || !widget.completing || !_leadDone || widget.holdFold) return;
    if (_jumped) {
      widget.onCompleted();
    } else if (!_fold.isAnimating && !_fold.isCompleted) {
      _fold.forward(from: 0);
    }
  }

  void _onFoldStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) widget.onCompleted();
  }

  @override
  void didUpdateWidget(CompletionCollapse old) {
    super.didUpdateWidget(old);
    if (widget.completing && !old.completing) _start();
    if (!widget.completing && old.completing) _reset();
    if (old.holdFold && !widget.holdFold) _tryFold();
  }

  void _reset() {
    _lead.reset();
    _fold.reset();
    _launched = false;
    _leadDone = false;
    _jumped = false;
  }

  @override
  void dispose() {
    _lead.dispose();
    _fold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_lead, _fold]),
      builder: (context, _) {
        if (!widget.completing) {
          return widget.builder(context, CompletionProgress.idle);
        }
        final ms = _leadLength.inMilliseconds;
        double span(Duration from, Duration length, Curve curve) {
          final begin = from.inMilliseconds / ms;
          // The strike can run past a short lead (300 ms): it ends with it.
          final end = ((from + length).inMilliseconds / ms).clamp(0.0, 1.0);
          return Interval(begin, end, curve: curve).transform(_lead.value);
        }

        final progress = _jumped
            ? const CompletionProgress(active: true, check: 1, strike: 1)
            : CompletionProgress(
                active: true,
                check: span(
                  Duration.zero,
                  AuroraMotionTasks.checkPop,
                  AuroraMotion.overshoot,
                ),
                strike: span(
                  AuroraMotionTasks.strikeDelay,
                  AuroraMotionTasks.strike,
                  AuroraMotion.out,
                ),
              );
        final factor = 1 - AuroraMotionTasks.standard.transform(_fold.value);
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: factor,
            child: Opacity(
              opacity: factor,
              child: widget.builder(context, progress),
            ),
          ),
        );
      },
    );
  }
}
