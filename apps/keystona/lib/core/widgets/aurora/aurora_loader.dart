import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../motion/arch/arch_geometry.dart';
import '../../motion/arch/arch_painter.dart';
import '../../motion/motion_flags.dart';
import '../../motion/motion_scope.dart';
import '../../theme/aurora_arch.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import 'save_copy.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_typography.dart';
import 'aurora_button.dart';

/// What an [AuroraLoader] shows (A3).
enum AuroraLoaderState {
  /// The keystone floats above the gap.
  loading,

  /// The keystone drops in and turns lime.
  done,

  /// The keystone wobbles and tips out; "Try again" when [AuroraLoader.onRetry]
  /// is set.
  failed,
}

/// The keystone loader that replaces every spinner (A3, board MoLoader).
///
/// Loading floats the keystone above the gap (the loop stops when the widget
/// is not visible, via `TickerMode`, and under Low Power Mode). Done drops it
/// in and turns it lime. Failed wobbles and tips it out, with "Try again"
/// when [onRetry] is set. Reduce Motion or the arch group off: a still arch
/// and the text.
class AuroraLoader extends StatefulWidget {
  const AuroraLoader({
    super.key,
    this.state = AuroraLoaderState.loading,
    this.size,
    this.tone = ArchTone.paper,
    this.onRetry,
    this.semanticLabel,
  });

  final AuroraLoaderState state;

  /// The arch's edge in logical px (scaled by `context.aurora` inside).
  /// Null uses the default loader size token.
  final double? size;

  final ArchTone tone;

  /// Shown as "Try again" in the failed state.
  final VoidCallback? onRetry;

  /// Screen-reader label; defaults to "Loading".
  final String? semanticLabel;

  @override
  State<AuroraLoader> createState() => _AuroraLoaderState();
}

class _AuroraLoaderState extends State<AuroraLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  MotionSettings _motion = const MotionSettings();
  bool _started = false;

  bool get _animates => _motion.animates(MotionGroup.arch);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = AuroraMotion.of(context);
    _drive();
  }

  @override
  void didUpdateWidget(AuroraLoader old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _drive();
  }

  void _drive() {
    _c.stop();
    if (!_animates) {
      _c.value = 1;
      return;
    }
    switch (widget.state) {
      case AuroraLoaderState.loading:
        _c.duration = AuroraMotionSave.loaderFloat;
        _c.value = 0;
        if (_motion.loops(MotionGroup.arch)) _c.repeat(reverse: true);
      case AuroraLoaderState.done:
        _c.duration = AuroraMotionSave.loaderDrop;
        _c.forward(from: _started ? 0 : 1);
      case AuroraLoaderState.failed:
        _c.duration = AuroraMotionSave.loaderFail;
        _c.forward(from: _started ? 0 : 1);
    }
    _started = true;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final edge = a.of(widget.size ?? AuroraMotionSave.loaderSize);
    final geometry = ArchGeometry.forSize(edge);
    final state = widget.state;
    final tone = state == AuroraLoaderState.done
        ? widget.tone.copyWith(key: AuroraColors.lime)
        : widget.tone;
    final animates = _animates;
    final failed = state == AuroraLoaderState.failed;

    final mark = SizedBox.square(
      dimension: edge,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: ArchPainter.animated(
            geometry: geometry,
            tone: tone,
            animation: _c,
            poseAt: (t) => loaderPoseAt(state, t, animates),
          ),
        ),
      ),
    );

    final label = failed
        ? SaveCopy.loadFailed
        : (widget.semanticLabel ?? SaveCopy.loading);
    return Semantics(
      label: label,
      liveRegion: failed,
      child: ExcludeSemantics(
        excluding: !failed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: mark),
            if (failed) ...[
              SizedBox(height: a.of(AuroraMotionSave.loaderTextGap)),
              ExcludeSemantics(
                child: Text(SaveCopy.loadFailed, style: AuroraType.body),
              ),
              if (widget.onRetry != null)
                GhostButton(label: SaveCopy.retry, onPressed: widget.onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

/// The loader's pose for [state] at controller value [t]. Offsets are in the
/// arch's view-box units.
@visibleForTesting
ArchPose loaderPoseAt(AuroraLoaderState state, double t, bool animates) {
  const float = AuroraMotionSave.keystoneFloat;
  switch (state) {
    case AuroraLoaderState.loading:
      // Keystone hovers above the gap; the loop bobs it.
      final bob = animates ? AuroraMotionSave.float.transform(t) : 0.0;
      return ArchPose(
        stones: [
          StonePose.rest,
          StonePose(
            offset: Offset(0, -float - bob * AuroraMotionSave.loaderBob),
          ),
          StonePose.rest,
        ],
      );
    case AuroraLoaderState.done:
      final d = AuroraMotion.overshoot.transform(t);
      return ArchPose(
        stones: [
          StonePose.rest,
          StonePose(offset: Offset(0, -float * (1 - d))),
          StonePose.rest,
        ],
      );
    case AuroraLoaderState.failed:
      // First 45%: wobble in place; then tip out and fall away.
      const split = 0.45;
      if (t < split) {
        final w =
            math.sin(t / split * math.pi * 3) *
            AuroraMotionSave.loaderWobbleRad;
        return ArchPose(
          stones: [
            StonePose.rest,
            StonePose(
              offset: const Offset(0, -float),
              rotation: w,
              origin: Alignment.bottomCenter,
            ),
            StonePose.rest,
          ],
        );
      }
      final o = AuroraMotion.out.transform((t - split) / (1 - split));
      final keep = 1 - o;
      return ArchPose(
        stones: [
          StonePose.rest,
          StonePose(
            opacity: keep,
            offset: Offset(
              AuroraMotionSave.loaderTipDrop * o * 0.6,
              -float + AuroraMotionSave.loaderTipDrop * o,
            ),
            rotation: AuroraMotionSave.loaderTipRad * o,
            origin: Alignment.bottomCenter,
          ),
          StonePose.rest,
        ],
      );
  }
}
