import 'package:flutter/material.dart';

import '../../../../core/motion/motion_loop.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../providers/offline_task_queue_provider.dart';
import '../../tasks_copy.dart';

/// The right edge of a row that was checked off offline (D9): three waiting
/// dots while the change is really queued, a lime check once the server has
/// said yes. With Reduce Motion the dots stay still and the check crossfades.
class OfflineSyncSlot extends StatelessWidget {
  const OfflineSyncSlot({super.key, required this.status});

  final RowSync status;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final animates = AuroraMotion.of(context).animates();
    final acked = status == RowSync.acked;
    return SizedBox(
      width: a.of(AuroraMotionOffline.slotWidth),
      height: a.of(AuroraMotionOffline.slotWidth),
      child: AnimatedSwitcher(
        duration: animates
            ? AuroraMotionOffline.dotsOut
            : AuroraMotionOffline.limePop,
        child: acked
            ? const _LimeCheck(key: ValueKey('lime'))
            : const WaitingDots(key: ValueKey('dots')),
      ),
    );
  }
}

class _LimeCheck extends StatelessWidget {
  const _LimeCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final animates = AuroraMotion.of(context).animates();
    final circle = Container(
      width: a.of(AuroraMotionOffline.limeSize),
      height: a.of(AuroraMotionOffline.limeSize),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AuroraColors.lime,
      ),
      child: Icon(
        Icons.check,
        size: a.of(AuroraMotionOffline.limeGlyph),
        color: AuroraColors.limeDeep,
      ),
    );
    if (!animates) return circle;
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: AuroraMotionOffline.limeStartScale,
        end: AuroraMotionOffline.limeRestScale,
      ),
      duration: AuroraMotionOffline.limePop,
      curve: AuroraMotion.overshoot,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: circle,
    );
  }
}

/// Three soft dots, each fading .25 -> 1 -> .25 on a 1 s loop, 150 ms apart.
class WaitingDots extends StatefulWidget {
  const WaitingDots({super.key});

  @override
  State<WaitingDots> createState() => _WaitingDotsState();
}

class _WaitingDotsState extends State<WaitingDots>
    with SingleTickerProviderStateMixin, MotionLoopMixin<WaitingDots> {
  late final AnimationController _c;

  @override
  AnimationController get loopController => _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: AuroraMotionOffline.dotsPeriod,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _opacity(int i) {
    final looping = AuroraMotion.of(context).loops(null);
    if (!looping) return 1;
    final shift =
        AuroraMotionOffline.dotsStagger.inMicroseconds *
        i /
        AuroraMotionOffline.dotsPeriod.inMicroseconds;
    final t = (_c.value - shift) % 1.0;
    final wave = AuroraMotionOffline.dotsCurve.transform(
      t < 0.5 ? t * 2 : (1 - t) * 2,
    );
    return AuroraMotionOffline.dotMinOpacity +
        (1 - AuroraMotionOffline.dotMinOpacity) * wave;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      label: TasksCopy.waitingSemantics,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) SizedBox(width: a.of(AuroraMotionOffline.dotGap)),
                Opacity(
                  opacity: _opacity(i),
                  child: Container(
                    width: a.of(AuroraMotionOffline.dotSize),
                    height: a.of(AuroraMotionOffline.dotSize),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AuroraColors.ink.withValues(
                        alpha: AuroraMotionOffline.dotInkOpacity,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
