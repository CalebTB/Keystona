import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/aurora_arch.dart';

/// The arch's paths in its 100-unit view box, ported from
/// `design/motion/Arch.dc.html` (`renderVals`). The one brand geometry: the
/// logo, launch, loader and Save all draw from it.
///
/// Built once per configuration and cached, so painters never rebuild paths
/// mid-animation.
class ArchGeometry {
  ArchGeometry._({
    required this.stoneCount,
    required this.hasPiers,
    required this.stones,
    required this.stoneBounds,
    required this.leftPier,
    required this.rightPier,
    required this.center,
    required this.bounds,
  });

  /// The cached geometry for [stones] (5 or 3), with or without piers.
  factory ArchGeometry({
    int stones = AuroraArch.stones,
    bool piers = true,
    double? gap,
  }) {
    final g = gap ??
        (stones == AuroraArch.stonesThreePiece
            ? AuroraArch.gapThreePiece
            : AuroraArch.gap);
    return _cache.putIfAbsent(
      (stones, piers, g),
      () => _build(stones, piers, g),
    );
  }

  /// The full five-stone arch with piers.
  static final ArchGeometry full = ArchGeometry();

  /// The three-piece arch for small sizes (A4, under 28 px).
  static final ArchGeometry threePiece =
      ArchGeometry(stones: AuroraArch.stonesThreePiece);

  /// The geometry to use at [edge] logical px: three-piece below 28.
  static ArchGeometry forSize(double edge) =>
      edge < AuroraArch.threePieceBelow ? threePiece : full;

  static final Map<(int, bool, double), ArchGeometry> _cache = {};

  /// Number of voussoirs, keystone included.
  final int stoneCount;

  final bool hasPiers;

  /// The stones from left to right; [keystoneIndex] is the keystone.
  final List<Path> stones;

  /// Each stone's bounds, for transforms around the stone's own box.
  final List<Rect> stoneBounds;

  /// Piers (null when [hasPiers] is false).
  final Path? leftPier;
  final Path? rightPier;

  /// Centre of the rings (middle of the springing line): the zoom origin
  /// for A2 and the keystone ring's anchor.
  final Offset center;

  /// Footprint of the whole mark, round stroke included.
  final Rect bounds;

  int get keystoneIndex => (stoneCount - 1) ~/ 2;

  Path get keystone => stones[keystoneIndex];

  Rect get keystoneBounds => stoneBounds[keystoneIndex];

  /// Stroke width that rounds every corner (drawn with a round join).
  double get strokeWidth => AuroraArch.round;

  /// Radius of the opening, for clipping or zooming through it.
  double get openingRadius => AuroraArch.innerRadius + AuroraArch.round / 2;

  static ArchGeometry _build(int n, bool piers, double gap) {
    const r = AuroraArch.outerRadius;
    const ri = AuroraArch.innerRadius;
    const k = AuroraArch.round;
    const lift = AuroraArch.keystoneLift;
    const pierH = AuroraArch.pierHeight;
    const cx = AuroraArch.viewBox / 2;
    final cy = AuroraArch.viewBox / 2 +
        (r + lift - (piers ? gap + pierH : 0)) / 2;
    final d = gap / 2 + k / 2;
    const foot = k / 2;
    const ro = r - k / 2;
    const rIn = ri + k / 2;
    const rk = r + lift - k / 2;

    double rad(double a) => a * math.pi / 180;
    double deg(double x) => x * 180 / math.pi;
    Offset pt(double rr, double a) =>
        Offset(cx + rr * math.cos(rad(a)), cy - rr * math.sin(rad(a)));
    double off(double dist, double rr) =>
        deg(math.asin(math.min(AuroraArch.asinLimit, dist / rr)));

    final step = 180 / n;
    final mid = (n - 1) ~/ 2;
    final stones = <Path>[];
    for (var i = 0; i < n; i++) {
      final a1 = 180 - i * step;
      final a2 = a1 - step;
      final d1 = i == 0 ? foot : d;
      final d2 = i == n - 1 ? foot : d;
      final i1 = a1 - off(d1, rIn);
      final i2 = a2 + off(d2, rIn);
      final p = Path();
      if (i == mid) {
        // Keystone: flat top on the keystone ring.
        final o1 = a1 - off(d1, rk);
        final o2 = a2 + off(d2, rk);
        final s = pt(rk, o1);
        p
          ..moveTo(s.dx, s.dy)
          ..lineTo(pt(rk, o2).dx, pt(rk, o2).dy)
          ..lineTo(pt(rIn, i2).dx, pt(rIn, i2).dy)
          ..arcToPoint(
            pt(rIn, i1),
            radius: const Radius.circular(rIn),
            clockwise: false,
          )
          ..close();
      } else {
        final o1 = a1 - off(d1, ro);
        final o2 = a2 + off(d2, ro);
        final s = pt(ro, o1);
        p
          ..moveTo(s.dx, s.dy)
          ..arcToPoint(pt(ro, o2), radius: const Radius.circular(ro))
          ..lineTo(pt(rIn, i2).dx, pt(rIn, i2).dy)
          ..arcToPoint(
            pt(rIn, i1),
            radius: const Radius.circular(rIn),
            clockwise: false,
          )
          ..close();
      }
      stones.add(p);
    }

    Path? left;
    Path? right;
    if (piers) {
      final y1 = cy + gap + k / 2;
      final y2 = cy + gap + pierH - k / 2;
      left = Path()
        ..addRect(Rect.fromLTRB(cx - r + k / 2, y1, cx - ri - k / 2, y2));
      right = Path()
        ..addRect(Rect.fromLTRB(cx + ri + k / 2, y1, cx + r - k / 2, y2));
    }

    final bounds = Rect.fromLTRB(
      cx - r,
      cy - r - lift,
      cx + r,
      piers ? cy + gap + pierH : cy,
    );

    return ArchGeometry._(
      stoneCount: n,
      hasPiers: piers,
      stones: List.unmodifiable(stones),
      stoneBounds: List.unmodifiable(stones.map((s) => s.getBounds())),
      leftPier: left,
      rightPier: right,
      center: Offset(cx, cy),
      bounds: bounds,
    );
  }
}
