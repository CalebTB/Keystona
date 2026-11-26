import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../overdue/health_pip.dart';
import 'home_rings_painter.dart';

/// The Health card's 2.5 % pulse when the lime pip lands (C1). It scales the
/// card only; nothing inside rebuilds.
class HomeHeroPulse extends StatefulWidget {
  const HomeHeroPulse({super.key, required this.child});

  final Widget child;

  @override
  State<HomeHeroPulse> createState() => _HomeHeroPulseState();
}

class _HomeHeroPulseState extends State<HomeHeroPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    final up = AuroraMotionHomeHero.cardPulseUp;
    final total = up + AuroraMotionHomeHero.cardPulseDown;
    _pulse = AnimationController(vsync: this, duration: total);
    final split = up.inMilliseconds / total.inMilliseconds;
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: AuroraMotionHomeHero.cardRestScale,
          end: AuroraMotionHomeHero.cardPulseScale,
        ).chain(CurveTween(curve: AuroraMotionHomeHero.cardPulseUpCurve)),
        weight: split,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: AuroraMotionHomeHero.cardPulseScale,
          end: AuroraMotionHomeHero.cardRestScale,
        ).chain(CurveTween(curve: AuroraMotionHomeHero.cardPulseDownCurve)),
        weight: 1 - split,
      ),
    ]).animate(_pulse);
    HealthPipTarget.registerLanding(_land);
  }

  void _land() {
    if (!mounted || !AuroraMotion.of(context).animates()) return;
    _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    HealthPipTarget.unregisterLanding(_land);
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// The three rings with their A11 motion: the Maintenance ring dims while
/// tasks are overdue; a pillar that goes up lifts its ring and a ripple
/// pulses out. The first build draws static, and Reduce Motion shows only
/// the end state (dimmed or not). Only this widget's painter repaints.
class HomeHeroRings extends StatefulWidget {
  const HomeHeroRings({
    super.key,
    required this.size,
    required this.fractions,
    required this.dimMaintenance,
  });

  final double size;
  final List<double> fractions;
  final bool dimMaintenance;

  @override
  State<HomeHeroRings> createState() => _HomeHeroRingsState();
}

class _HomeHeroRingsState extends State<HomeHeroRings>
    with TickerProviderStateMixin {
  late final AnimationController _dim;
  late final AnimationController _lift;
  late final AnimationController _ripple;
  late final Animation<double> _envelope;
  List<bool> _lifted = const [false, false, false];

  @override
  void initState() {
    super.initState();
    _dim = AnimationController(
      vsync: this,
      duration: AuroraMotionHomeHero.dimFade,
      value: widget.dimMaintenance ? 1 : 0,
    );
    _lift = AnimationController(
      vsync: this,
      duration: AuroraMotionHomeHero.liftUp + AuroraMotionHomeHero.liftDown,
    );
    _ripple = AnimationController(
      vsync: this,
      duration: AuroraMotionHomeHero.ripple,
    );
    final up = AuroraMotionHomeHero.liftUp.inMilliseconds;
    final total = up + AuroraMotionHomeHero.liftDown.inMilliseconds;
    // Up on `out`-like ease, then back: a single 0 -> 1 -> 0 envelope.
    _envelope = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: AuroraMotionHomeHero.liftRest,
          end: AuroraMotionHomeHero.liftPeak,
        ).chain(CurveTween(curve: AuroraMotion.out)),
        weight: up / total,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: AuroraMotionHomeHero.liftPeak,
          end: AuroraMotionHomeHero.liftRest,
        ).chain(CurveTween(curve: AuroraMotion.out)),
        weight: 1 - up / total,
      ),
    ]).animate(_lift);
  }

  @override
  void didUpdateWidget(HomeHeroRings old) {
    super.didUpdateWidget(old);
    final animates = AuroraMotion.of(context).animates();
    if (old.dimMaintenance != widget.dimMaintenance) {
      final target = widget.dimMaintenance ? 1.0 : 0.0;
      if (animates) {
        _dim.animateTo(target);
      } else {
        _dim.value = target;
      }
    }
    if (!animates) return;
    final rose = [
      for (var i = 0; i < 3; i++)
        i < old.fractions.length &&
            i < widget.fractions.length &&
            widget.fractions[i] > old.fractions[i],
    ];
    if (!rose.contains(true)) return;
    _lifted = rose;
    _lift.forward(from: 0);
    _ripple.forward(from: 0);
  }

  @override
  void dispose() {
    _dim.dispose();
    _lift.dispose();
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: HomeRingsPainter(
          fractions: widget.fractions,
          dim: _dim,
          lift: _envelope,
          ripple: _ripple,
          lifted: _lifted,
          liftPx: a.of(AuroraMotionHomeHero.liftRise),
        ),
      ),
    );
  }
}
