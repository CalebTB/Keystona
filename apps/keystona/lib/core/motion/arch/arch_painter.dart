import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_arch.dart';
import 'arch_geometry.dart';

/// Where one piece of the arch is in a frame. Offsets are in the arch's
/// 100-unit view box, so a pose is the same at every size.
@immutable
class StonePose {
  const StonePose({
    this.opacity = 1,
    this.offset = Offset.zero,
    this.scale = 1,
    this.scaleY = 1,
    this.rotation = 0,
    this.origin = Alignment.center,
  });

  /// 0 hides the piece; it is not painted at all.
  final double opacity;

  /// Translation in view-box units.
  final Offset offset;

  /// Uniform scale around [origin].
  final double scale;

  /// Extra vertical scale around [origin] (pier rise, settle squash).
  final double scaleY;

  /// Rotation in radians around [origin] (keystone wobble, tip out).
  final double rotation;

  /// Transform origin inside the piece's own bounds (CSS `transform-box:
  /// fill-box`). Piers rise from `Alignment.bottomCenter`.
  final Alignment origin;

  static const StonePose rest = StonePose();
  static const StonePose hidden = StonePose(opacity: 0);

  bool get isRest =>
      opacity == 1 &&
      offset == Offset.zero &&
      scale == 1 &&
      scaleY == 1 &&
      rotation == 0;

  @override
  bool operator ==(Object other) =>
      other is StonePose &&
      other.opacity == opacity &&
      other.offset == offset &&
      other.scale == scale &&
      other.scaleY == scaleY &&
      other.rotation == rotation &&
      other.origin == origin;

  @override
  int get hashCode =>
      Object.hash(opacity, offset, scale, scaleY, rotation, origin);
}

/// One frame of the arch: a pose per stone and pier, a pose for the whole
/// mark, and an optional tone override (keystone turns lime, arch goes
/// olive). Animations compute an [ArchPose] from their controller value; the
/// painter only draws it.
@immutable
class ArchPose {
  const ArchPose({
    this.stones = const <StonePose>[],
    this.leftPier = StonePose.rest,
    this.rightPier = StonePose.rest,
    this.whole = StonePose.rest,
    this.tone,
  });

  /// Left to right, keystone in the middle. Missing entries are at rest.
  final List<StonePose> stones;

  final StonePose leftPier;
  final StonePose rightPier;

  /// Applied to the whole mark around its bounds (A5 hop, A1 settle).
  final StonePose whole;

  /// Overrides the painter's tone for this frame.
  final ArchTone? tone;

  /// The finished arch.
  static const ArchPose rest = ArchPose();

  StonePose stone(int i) => i < stones.length ? stones[i] : StonePose.rest;

  @override
  bool operator ==(Object other) =>
      other is ArchPose &&
      listEquals(other.stones, stones) &&
      other.leftPier == leftPier &&
      other.rightPier == rightPier &&
      other.whole == whole &&
      other.tone == tone;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(stones), leftPier, rightPier, whole, tone);
}

/// Draws the arch from cached [ArchGeometry] paths. The 100-unit view box is
/// fitted to the shorter side of the canvas and centred.
///
/// Static: `ArchPainter(geometry:, tone:, pose:)`. Animated without
/// rebuilding widgets: `ArchPainter.animated(animation:, poseAt:)`, which
/// repaints from the animation. Wrap the `CustomPaint` in a
/// `RepaintBoundary` ([ArchMark] does).
class ArchPainter extends CustomPainter {
  ArchPainter({
    required this.geometry,
    required this.tone,
    this.pose = ArchPose.rest,
  }) : animation = null,
       poseAt = null;

  ArchPainter.animated({
    required this.geometry,
    required this.tone,
    required Animation<double> this.animation,
    required ArchPose Function(double t) this.poseAt,
  }) : pose = ArchPose.rest,
       super(repaint: animation);

  final ArchGeometry geometry;
  final ArchTone tone;
  final ArchPose pose;
  final Animation<double>? animation;
  final ArchPose Function(double t)? poseAt;

  final Paint _fill = Paint()..style = PaintingStyle.fill;
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  ArchPose get _current {
    final a = animation;
    final f = poseAt;
    return a != null && f != null ? f(a.value) : pose;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = _current;
    final t = p.tone ?? tone;
    final edge = size.shortestSide;
    final k = edge / AuroraArch.viewBox;
    canvas
      ..save()
      ..translate((size.width - edge) / 2, (size.height - edge) / 2)
      ..scale(k);
    _stroke.strokeWidth = geometry.strokeWidth;

    final whole = p.whole;
    if (whole.opacity <= 0) {
      canvas.restore();
      return;
    }
    _applyTransform(canvas, whole, geometry.bounds);

    if (geometry.hasPiers) {
      _piece(canvas, geometry.leftPier!, p.leftPier, t.stone, whole.opacity);
      _piece(canvas, geometry.rightPier!, p.rightPier, t.stone, whole.opacity);
    }
    for (var i = 0; i < geometry.stoneCount; i++) {
      final isKey = i == geometry.keystoneIndex;
      _piece(
        canvas,
        geometry.stones[i],
        p.stone(i),
        isKey ? t.key : t.stone,
        whole.opacity,
        edge: isKey ? t.keyStroke : null,
      );
    }
    canvas.restore();
  }

  void _piece(
    Canvas canvas,
    Path path,
    StonePose pose,
    Color color,
    double parentOpacity, {
    Color? edge,
  }) {
    final opacity = (pose.opacity * parentOpacity).clamp(0.0, 1.0);
    if (opacity <= 0) return;
    final c = color.withValues(alpha: color.a * opacity);
    _fill.color = c;
    _stroke.color = edge == null ? c : edge.withValues(alpha: edge.a * opacity);
    if (pose.isRest) {
      canvas
        ..drawPath(path, _fill)
        ..drawPath(path, _stroke);
      return;
    }
    canvas.save();
    _applyTransform(canvas, pose, path.getBounds());
    canvas
      ..drawPath(path, _fill)
      ..drawPath(path, _stroke)
      ..restore();
  }

  static void _applyTransform(Canvas canvas, StonePose pose, Rect box) {
    if (pose.offset == Offset.zero &&
        pose.scale == 1 &&
        pose.scaleY == 1 &&
        pose.rotation == 0) {
      return;
    }
    final o = pose.origin.withinRect(box);
    canvas
      ..translate(pose.offset.dx, pose.offset.dy)
      ..translate(o.dx, o.dy)
      ..rotate(pose.rotation)
      ..scale(pose.scale, pose.scale * pose.scaleY)
      ..translate(-o.dx, -o.dy);
  }

  @override
  bool shouldRepaint(ArchPainter old) =>
      old.geometry != geometry ||
      old.tone != tone ||
      old.pose != pose ||
      old.animation != animation ||
      old.poseAt != poseAt;
}

/// The still arch at [size] (the view-box edge, like the board's `size`).
/// Picks the three-piece arch under 28 px unless [geometry] is given.
class ArchMark extends StatelessWidget {
  const ArchMark({
    super.key,
    required this.size,
    this.tone = ArchTone.paper,
    this.pose = ArchPose.rest,
    this.geometry,
    this.semanticLabel,
  });

  final double size;
  final ArchTone tone;
  final ArchPose pose;
  final ArchGeometry? geometry;

  /// Null hides the mark from screen readers (it is decoration).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final paint = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: ArchPainter(
          geometry: geometry ?? ArchGeometry.forSize(size),
          tone: tone,
          pose: pose,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: paint)
        : Semantics(label: label, image: true, child: paint);
  }
}
