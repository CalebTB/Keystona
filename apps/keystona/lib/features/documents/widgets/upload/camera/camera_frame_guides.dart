import 'package:flutter/material.dart';

import '../../../../../core/motion/motion_loop.dart';
import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_docs_b.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_scale.dart';

/// The four corner guides of the viewfinder (C4). While the page is still
/// being lined up ([hunting]) they hunt: they drift in and out around the
/// frame. When edges are found ([ready]) they snap onto the page and turn
/// lime. This is the overlay only; the camera preview is not touched.
///
/// Reduce Motion: no hunting, and the snap is a colour fade.
class CameraFrameGuides extends StatefulWidget {
  const CameraFrameGuides({
    super.key,
    required this.ready,
    this.hunting = false,
  });

  final bool ready;

  /// The device finds edges but has not found any yet: hunt.
  final bool hunting;

  @override
  State<CameraFrameGuides> createState() => _CameraFrameGuidesState();
}

class _CameraFrameGuidesState extends State<CameraFrameGuides>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snap;

  @override
  void initState() {
    super.initState();
    _snap = AnimationController(
      vsync: this,
      duration: AuroraMotionUpload.scanSnap,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(CameraFrameGuides old) {
    super.didUpdateWidget(old);
    if (!widget.ready || old.ready) return;
    // Snap from the last hunt stop onto the page, with the overshoot spring.
    if (AuroraMotion.of(context).animates()) {
      _snap.forward(from: 0);
    } else {
      _snap.value = 1;
    }
  }

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hunting && !widget.ready) return const _HuntingCorners();
    final color = widget.ready
        ? AuroraColors.lime
        : AuroraCameraColors.cornerIdle;
    return AnimatedBuilder(
      animation: _snap,
      builder: (context, _) {
        final out = widget.ready
            ? AuroraMotionUpload.scanHuntOut.last *
                  (1 - AuroraMotion.overshoot.transform(_snap.value))
            : 0.0;
        return _Corners(color: color, out: out);
      },
    );
  }
}

/// The corners while edges are still being looked for: they drift in and out
/// (d2 of MmScan). Loops only where loops are allowed.
class _HuntingCorners extends StatefulWidget {
  const _HuntingCorners();

  @override
  State<_HuntingCorners> createState() => _HuntingCornersState();
}

class _HuntingCornersState extends State<_HuntingCorners>
    with SingleTickerProviderStateMixin, MotionLoopMixin<_HuntingCorners> {
  late final AnimationController _hunt;

  @override
  AnimationController get loopController => _hunt;

  @override
  void initState() {
    super.initState();
    _hunt = AnimationController(
      vsync: this,
      duration: AuroraMotionUpload.scanHunt,
    );
  }

  @override
  void dispose() {
    _hunt.dispose();
    super.dispose();
  }

  /// Outward offset in logical pixels at hunt time [t] (0 to 1), linear
  /// between the board's stops and back to the first.
  static double _huntOut(double t) {
    final end = AuroraMotionUpload.scanHunt.inMilliseconds.toDouble();
    final ms = t * end;
    const at = AuroraMotionUpload.scanHuntAt;
    const out = AuroraMotionUpload.scanHuntOut;
    for (var i = 0; i < at.length; i++) {
      final next = i + 1 < at.length ? at[i + 1] : end;
      if (ms <= next) {
        final to = i + 1 < out.length ? out[i + 1] : out.first;
        return out[i] + (to - out[i]) * ((ms - at[i]) / (next - at[i]));
      }
    }
    return out.last;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _hunt,
    builder: (context, _) => _Corners(
      color: AuroraCameraColors.cornerIdle,
      out: _huntOut(_hunt.value),
    ),
  );
}

/// The four corner guides, [out] logical pixels outside the frame.
class _Corners extends StatelessWidget {
  const _Corners({required this.color, required this.out});

  final Color color;
  final double out;

  @override
  Widget build(BuildContext context) {
    final shift = context.aurora.of(out);
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (final corner in _Corner.values)
            Align(
              alignment: corner.alignment,
              child: Transform.translate(
                offset: Offset(
                  corner.left ? -shift : shift,
                  corner.top ? -shift : shift,
                ),
                child: _CornerGuide(corner: corner, color: color),
              ),
            ),
        ],
      ),
    );
  }
}

enum _Corner {
  topLeft(Alignment.topLeft),
  topRight(Alignment.topRight),
  bottomLeft(Alignment.bottomLeft),
  bottomRight(Alignment.bottomRight);

  const _Corner(this.alignment);

  final Alignment alignment;

  bool get top => alignment.y < 0;
  bool get left => alignment.x < 0;
}

class _CornerGuide extends StatelessWidget {
  const _CornerGuide({required this.corner, required this.color});

  final _Corner corner;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = BorderSide(
      color: color,
      width: AuroraCameraSizes.cornerStroke,
    );
    const none = BorderSide.none;
    const round = Radius.circular(AuroraCameraSizes.cornerRadius);
    return AnimatedContainer(
      duration: AuroraMotion.of(context).duration(AuroraMotion.standard),
      curve: AuroraMotion.out,
      width: a.of(AuroraCameraSizes.cornerArm),
      height: a.of(AuroraCameraSizes.cornerArm),
      decoration: BoxDecoration(
        border: Border(
          top: corner.top ? side : none,
          bottom: corner.top ? none : side,
          left: corner.left ? side : none,
          right: corner.left ? none : side,
        ),
        borderRadius: BorderRadius.only(
          topLeft: corner.top && corner.left ? round : Radius.zero,
          topRight: corner.top && !corner.left ? round : Radius.zero,
          bottomLeft: !corner.top && corner.left ? round : Radius.zero,
          bottomRight: !corner.top && !corner.left ? round : Radius.zero,
        ),
      ),
    );
  }
}
