import 'package:flutter/material.dart';

import '../theme/aurora_colors.dart';
import '../theme/aurora_motion.dart';
import '../theme/aurora_radius.dart';
import '../theme/aurora_scale.dart';
import 'aurora/aurora_skeleton_scope.dart';

/// Shimmer placeholder card shown while content is loading.
///
/// Aurora spec: ink-hairline base (no tinted fill), lighter shimmer band,
/// default 16 px radius (AuroraRadius.xl). The sweep comes from the one shared
/// [AuroraSkeletonScope] clock (C10): no controller per card, and without a
/// scope above (a test, an isolated pump) the card shows the static base.
///
/// Matches the visual footprint of real content to minimise layout shift
/// when the actual data resolves. Use feature-specific skeletons that
/// compose multiple [LoadingSkeletonCard] instances for accurate layouts.
class LoadingSkeletonCard extends StatefulWidget {
  const LoadingSkeletonCard({
    super.key,
    required this.height,
    this.width,
    this.borderRadius,
  });

  /// Height of the placeholder box .
  final double height;

  /// Optional explicit width. Defaults to the full available width.
  final double? width;

  /// Corner radius. Defaults to AuroraRadius.xl (16px).
  final BorderRadius? borderRadius;

  @override
  State<LoadingSkeletonCard> createState() => _LoadingSkeletonCardState();
}

class _LoadingSkeletonCardState extends State<LoadingSkeletonCard> {
  AuroraShimmer? _shimmer;
  bool _subscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shimmer = AuroraSkeletonScope.maybeOf(context);
    final visible = TickerMode.of(context);
    if (shimmer != _shimmer) {
      _release();
      _shimmer = shimmer;
    }
    if (visible && !_subscribed) {
      _shimmer?.subscribe();
      _subscribed = _shimmer != null;
    } else if (!visible) {
      _release();
    }
  }

  void _release() {
    if (_subscribed) _shimmer?.unsubscribe();
    _subscribed = false;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? AuroraRadius.xl;
    final scale = context.aurora;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: widget.width ?? double.infinity,
          child: CustomPaint(
            painter: _ShimmerPainter(
              phase: _shimmer?.phase,
              radius: radius,
              start: scale.of(AuroraMotionLoad.shimmerStart),
              end: scale.of(AuroraMotionLoad.shimmerEnd),
              tile: scale.of(AuroraMotionLoad.shimmerTile),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter({
    required this.phase,
    required this.radius,
    required this.start,
    required this.end,
    required this.tile,
  }) : super(repaint: phase);

  final Animation<double>? phase;
  final BorderRadius radius;
  final double start;
  final double end;
  final double tile;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect);
    canvas.drawRRect(shape, Paint()..color = AuroraColors.inkBorder);
    final t = phase?.value ?? 0;
    if (phase == null || t == 0) return;
    final left = start + (end - start) * t;
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              AuroraColors.inkBorder,
              AuroraColors.inkDisabledFill,
              AuroraColors.inkBorder,
            ],
          ).createShader(Rect.fromLTWH(left, 0, tile, size.height)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) =>
      old.phase != phase ||
      old.radius != radius ||
      old.start != start ||
      old.end != end ||
      old.tile != tile;
}
