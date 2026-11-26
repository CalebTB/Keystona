import 'package:flutter/cupertino.dart';

import '../../motion/arch/arch_geometry.dart';
import '../../motion/arch/arch_painter.dart';
import '../../motion/haptics.dart';
import '../../theme/aurora_arch.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_typography.dart';

/// A7: pull to refresh that builds the arch (board `MoPull`). A sliver that
/// replaces `CupertinoSliverRefreshControl`.
///
/// While the finger pulls, the four stones appear one by one (a light haptic
/// as each lands) and the keystone appears at the trigger distance. On
/// release the keystone floats and bobs while [onRefresh] runs, then drops
/// and locks. It locks olive only when [onRefresh] succeeded; on failure it
/// drops coral. Reduce Motion shows "Updating…" and no arch.
///
/// The refresh future the sliver waits on also covers the lock and a short
/// hold, so the arch is seen to land before the indicator folds away.
class AuroraArchRefresh extends StatefulWidget {
  const AuroraArchRefresh({super.key, required this.onRefresh});

  /// Reloads the screen. A thrown error counts as a failed refresh; it is
  /// not rethrown (the screen shows its own error state).
  final Future<void> Function() onRefresh;

  /// Shown instead of the arch under Reduce Motion.
  static const String updatingLabel = 'Updating…';

  /// The keystone's y offset (view-box units) while refreshing, at [t] (0 to
  /// 1 over one bob period).
  static double bobOffset(double t) {
    const low = AuroraMotionRefresh.bobLow;
    const high = AuroraMotionRefresh.bobHigh;
    const peak = AuroraMotionRefresh.bobPeak;
    const mid = AuroraMotionRefresh.bobMid;
    const end = AuroraMotionRefresh.keystoneFloat;
    if (t < peak) return _lerp(low, high, t / peak);
    if (t < mid) return _lerp(high, low, (t - peak) / (mid - peak));
    return _lerp(low, end, (t - mid) / (1 - mid));
  }

  /// The arch while the finger pulls, at [progress] (pulled distance over
  /// the trigger distance, clamped to 0..1).
  static ArchPose pullPose(double progress) {
    final stones = List<StonePose>.filled(5, StonePose.rest);
    final order = AuroraMotionRefresh.stoneOrder;
    for (var i = 0; i < order.length; i++) {
      final (from, to) = AuroraMotionRefresh.stoneSpans[i];
      final u = AuroraMotionRefresh.stoneCurve.transform(
        _span(progress, from, to),
      );
      final off = AuroraMotionRefresh.stoneFrom[i];
      stones[order[i]] = StonePose(
        opacity: u,
        offset: Offset(off.dx * (1 - u), off.dy * (1 - u)),
      );
    }
    final (kFrom, kTo) = AuroraMotionRefresh.keystoneSpan;
    final k = _span(progress, kFrom, kTo);
    stones[2] = StonePose(
      opacity: k,
      offset: Offset(
        0,
        _lerp(
          AuroraMotionRefresh.keystoneFrom,
          AuroraMotionRefresh.keystoneFloat,
          k,
        ),
      ),
    );
    return ArchPose(stones: stones);
  }

  /// How many stones have landed at [progress] (for the haptic ticks).
  static int stonesLanded(double progress) => [
    for (final s in AuroraMotionRefresh.stoneSpans)
      if (progress >= s.$2) s,
  ].length;

  /// The keystone's y offset, fill and stroke at [t] (0 to 1 over the lock).
  /// [succeeded] decides the final colours: lime fill with an olive stroke,
  /// or coral for both.
  static (double, Color, Color) lockKeystone(
    double t, {
    required bool succeeded,
  }) {
    const float = AuroraMotionRefresh.keystoneFloat;
    const fallEnd = AuroraMotionRefresh.lockFallEnd;
    const upEnd = AuroraMotionRefresh.lockUpEnd;
    const bounce = AuroraMotionRefresh.lockBounce;
    const coral = AuroraColors.coral;
    final fill = succeeded ? AuroraColors.lime : coral;
    final edge = succeeded ? AuroraColors.olive : coral;
    if (t < fallEnd) {
      final u = AuroraMotionRefresh.fallCurve.transform(t / fallEnd);
      return (_lerp(float, 0, u), coral, coral);
    }
    if (t < upEnd) {
      final u = (t - fallEnd) / (upEnd - fallEnd);
      return (
        _lerp(0, bounce, AuroraMotionRefresh.upCurve.transform(u)),
        Color.lerp(coral, fill, u)!,
        Color.lerp(coral, edge, u)!,
      );
    }
    final u = (t - upEnd) / (1 - upEnd);
    return (
      _lerp(bounce, 0, AuroraMotionRefresh.settleCurve.transform(u)),
      fill,
      edge,
    );
  }

  static double _span(double p, double from, double to) =>
      ((p - from) / (to - from)).clamp(0.0, 1.0);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  State<AuroraArchRefresh> createState() => _AuroraArchRefreshState();
}

class _AuroraArchRefreshState extends State<AuroraArchRefresh>
    with TickerProviderStateMixin {
  late final AnimationController _bob;
  late final AnimationController _lock;

  /// Set when the refresh future settled: the arch is locking or locked.
  bool _locking = false;
  bool _succeeded = true;
  int _landed = 0;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: AuroraMotionRefresh.bobPeriod,
    );
    _lock = AnimationController(
      vsync: this,
      duration: AuroraMotionRefresh.lock,
    );
  }

  @override
  void dispose() {
    _bob.dispose();
    _lock.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final animates = AuroraMotion.of(context).animates();
    final loops = AuroraMotion.of(context).loops();
    _locking = false;
    _succeeded = true;
    _lock.value = 0;
    if (loops) _bob.repeat();
    var ok = true;
    try {
      await widget.onRefresh();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    _bob.stop();
    _succeeded = ok;
    _locking = true;
    if (!animates) {
      _lock.value = 1;
      return;
    }
    if (ok) AuroraHaptics.firm(context);
    await _lock.forward(from: 0);
    if (!mounted) return;
    await Future<void>.delayed(AuroraMotionRefresh.lockHold);
  }

  Widget _indicator(
    BuildContext context,
    RefreshIndicatorMode mode,
    double pulled,
    double trigger,
    double extent,
  ) {
    if (mode == RefreshIndicatorMode.inactive) {
      _landed = 0;
      _locking = false;
      return const SizedBox.shrink();
    }
    final settings = AuroraMotion.of(context);
    final refreshing =
        mode == RefreshIndicatorMode.refresh ||
        mode == RefreshIndicatorMode.done;
    if (!settings.animates()) {
      return refreshing
          ? Center(
              child: Text(
                AuroraArchRefresh.updatingLabel,
                style: AuroraType.label,
              ),
            )
          : const SizedBox.shrink();
    }
    final progress = trigger <= 0 ? 0.0 : (pulled / trigger).clamp(0.0, 1.0);
    if (!refreshing) {
      final landed = AuroraArchRefresh.stonesLanded(progress);
      if (landed > _landed) AuroraHaptics.light(context);
      _landed = landed;
    }
    final a = context.aurora;
    final box =
        a.of(AuroraMotionRefresh.archSize) +
        a.of(AuroraMotionRefresh.archBottomGap);
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: box,
        maxHeight: box,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: a.of(AuroraMotionRefresh.archBottomGap),
          ),
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge(<Listenable>[_bob, _lock]),
                builder: (context, _) => ArchMark(
                  size: a.of(AuroraMotionRefresh.archSize),
                  geometry: ArchGeometry.full,
                  tone: _tone(),
                  pose: _pose(refreshing, progress),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ArchTone _tone() {
    if (!_locking) return ArchTone.paper;
    final (_, fill, edge) = AuroraArchRefresh.lockKeystone(
      _lock.value,
      succeeded: _succeeded,
    );
    return ArchTone.paper.copyWith(key: fill, keyStroke: edge);
  }

  ArchPose _pose(bool refreshing, double progress) {
    if (!refreshing) return AuroraArchRefresh.pullPose(progress);
    final double y;
    if (_locking) {
      y = AuroraArchRefresh.lockKeystone(_lock.value, succeeded: _succeeded).$1;
    } else {
      y = AuroraArchRefresh.bobOffset(_bob.value);
    }
    return ArchPose(
      stones: [
        StonePose.rest,
        StonePose.rest,
        StonePose(offset: Offset(0, y)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return CupertinoSliverRefreshControl(
      refreshTriggerPullDistance: a.of(AuroraMotionRefresh.triggerDistance),
      refreshIndicatorExtent: a.of(AuroraMotionRefresh.indicatorExtent),
      builder: _indicator,
      onRefresh: _run,
    );
  }
}
