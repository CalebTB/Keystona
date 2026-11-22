import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../../core/theme/aurora_motion.dart';

/// D4: a page you can pinch (zoom follows the point between the fingers) and
/// double-tap (springs back to fit; at fit it zooms in around the tap).
///
/// Built on [InteractiveViewer], which keeps the focal point under the
/// fingers. [onZoomed] reports whether the page is zoomed in so a parent
/// pager can stop swiping while the user pans. Reduce Motion: the double-tap
/// jumps.
class ZoomablePage extends StatefulWidget {
  const ZoomablePage({super.key, required this.child, this.onZoomed});

  final Widget child;
  final ValueChanged<bool>? onZoomed;

  @override
  State<ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<ZoomablePage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _spring = AnimationController.unbounded(
    vsync: this,
  );
  bool _zoomed = false;
  Offset _tapAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_report);
  }

  @override
  void dispose() {
    _transform.removeListener(_report);
    _transform.dispose();
    _spring.dispose();
    super.dispose();
  }

  VoidCallback? _tick;

  void _stopSpring() {
    _spring.stop();
    final tick = _tick;
    if (tick != null) _spring.removeListener(tick);
    _tick = null;
  }

  double get _scale => _transform.value.getMaxScaleOnAxis();

  void _report() {
    final zoomed = _scale > AuroraMotionDocs.fitEpsilon;
    if (zoomed == _zoomed) return;
    _zoomed = zoomed;
    widget.onZoomed?.call(zoomed);
  }

  void _doubleTap() {
    final from = _transform.value;
    final fromScale = from.getMaxScaleOnAxis();
    final fromX = from.storage[12];
    final fromY = from.storage[13];
    final toScale = _zoomed ? 1.0 : AuroraMotionDocs.doubleTapZoom;
    final toX = _zoomed ? 0.0 : _tapAt.dx * (1 - toScale);
    final toY = _zoomed ? 0.0 : _tapAt.dy * (1 - toScale);

    Matrix4 at(double t) {
      final s = fromScale + (toScale - fromScale) * t;
      return Matrix4.identity()
        ..translateByDouble(
          fromX + (toX - fromX) * t,
          fromY + (toY - fromY) * t,
          0,
          1,
        )
        ..scaleByDouble(s, s, 1, 1);
    }

    _stopSpring();
    if (!AuroraMotion.of(context).animates()) {
      _transform.value = at(1);
      return;
    }
    _spring.value = 0;
    void tick() => _transform.value = at(_spring.value);
    _tick = tick;
    _spring.addListener(tick);
    _spring
        .animateWith(SpringSimulation(AuroraMotion.spring, 0, 1, 0))
        .whenComplete(() {
          if (_tick != tick) return;
          _stopSpring();
          _transform.value = at(1);
        });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTapDown: (d) => _tapAt = d.localPosition,
      onDoubleTap: _doubleTap,
      child: InteractiveViewer(
        transformationController: _transform,
        maxScale: AuroraMotionDocs.maxZoom,
        child: widget.child,
      ),
    );
  }
}
