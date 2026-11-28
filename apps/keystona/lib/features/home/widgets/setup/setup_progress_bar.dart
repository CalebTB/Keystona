import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import 'setup_step_state.dart';

/// One segment per step: olive when done, an outline otherwise. The guide
/// look fills a partly done segment with cobalt; the day-one look outlines
/// the next step in cobalt.
class SetupProgressBar extends StatefulWidget {
  const SetupProgressBar({
    super.key,
    required this.steps,
    this.guide = false,
    this.play,
  });

  final List<SetupStep> steps;
  final bool guide;

  /// The motion to play: new done segments lay in, the last one drops.
  final SetupPlay? play;

  @override
  State<SetupProgressBar> createState() => _SetupProgressBarState();
}

class _SetupProgressBarState extends State<SetupProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Set<int> _laying = const {};
  int? _dropping;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AuroraMotionSetup.lay,
      value: 1,
    );
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(SetupProgressBar old) {
    super.didUpdateWidget(old);
    if (!identical(old.play, widget.play)) _play();
  }

  void _play() {
    final play = widget.play;
    if (play == null || !AuroraMotion.of(context).animates()) return;
    final steps = widget.steps;
    final fresh = <int>[
      for (var i = 0; i < steps.length; i++)
        if (steps[i].done && play.fresh.contains(steps[i].id)) i,
    ];
    if (fresh.isEmpty) return;
    final last = play.finish ? fresh.last : null;
    _dropping = last;
    _laying = {...fresh}..remove(last);
    _ctrl.duration = last == null
        ? AuroraMotionSetup.lay
        : AuroraMotionSetup.drop;
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final steps = widget.steps;
    final guide = widget.guide;
    SetupStep? next;
    for (final s in steps) {
      if (!s.done) {
        next = s;
        break;
      }
    }
    final height = a.of(
      guide ? AuroraSetupSizes.barHeightGuide : AuroraSetupSizes.barHeightDay,
    );
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSetupSizes.barGap)),
            Expanded(
              child: _Motion(
                animation: _ctrl,
                mode: i == _dropping
                    ? _Mode.drop
                    : (_laying.contains(i) ? _Mode.lay : null),
                fromLeft: i.isEven,
                child: _Segment(
                  height: height,
                  state: SetupStepState.of(steps[i], next),
                  progress: steps[i].progress,
                  guide: guide,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _Mode { lay, drop }

/// Lays a stone (fade in, settle from the side) or drops the keystone.
class _Motion extends StatelessWidget {
  const _Motion({
    required this.animation,
    required this.mode,
    required this.fromLeft,
    required this.child,
  });

  final Animation<double> animation;
  final _Mode? mode;
  final bool fromLeft;
  final Widget child;

  static final Animatable<double> _dropY = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: -AuroraMotionSetup.dropFrom,
        end: 0.0,
      ).chain(CurveTween(curve: AuroraMotionSetup.dropFallCurve)),
      weight: AuroraMotionSetup.dropFallWeight,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.0,
        end: -AuroraMotionSetup.dropBounce,
      ).chain(CurveTween(curve: AuroraMotionSetup.dropBounceCurve)),
      weight: AuroraMotionSetup.dropBounceWeight,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: -AuroraMotionSetup.dropBounce,
        end: 0.0,
      ).chain(CurveTween(curve: AuroraMotionSetup.dropSettleCurve)),
      weight: AuroraMotionSetup.dropSettleWeight,
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    final mode = this.mode;
    if (mode == null) return child;
    final a = context.aurora;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        double opacity;
        Offset offset;
        if (mode == _Mode.lay) {
          final k = AuroraMotionSetup.layCurve.transform(t);
          opacity =
              AuroraMotionSetup.layFromOpacity +
              (1 - AuroraMotionSetup.layFromOpacity) * k;
          final side = fromLeft ? -1.0 : 1.0;
          offset = Offset(
            side * a.of(AuroraMotionSetup.layOffsetX) * (1 - k),
            a.of(AuroraMotionSetup.layOffsetY) * (1 - k),
          );
        } else {
          final hold = AuroraMotionSetup.dropHold;
          final fell = t <= hold ? 0.0 : (t - hold) / (1 - hold);
          opacity = t < hold ? AuroraMotionSetup.layFromOpacity : 1.0;
          offset = Offset(
            0,
            a.of(
              t <= hold ? -AuroraMotionSetup.dropFrom : _dropY.transform(fell),
            ),
          );
        }
        return Opacity(
          opacity: opacity,
          child: Transform.translate(offset: offset, child: child),
        );
      },
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.height,
    required this.state,
    required this.progress,
    required this.guide,
  });

  final double height;
  final SetupStepState state;
  final double progress;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    final done = state == SetupStepState.done;
    final highlight = !guide && state == SetupStepState.now;
    final fill = guide && state == SetupStepState.partial;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.bar,
        color: done ? AuroraColors.olive : null,
      ),
      foregroundDecoration: done
          ? null
          : BoxDecoration(
              borderRadius: AuroraRadius.bar,
              border: Border.all(
                color: highlight
                    ? AuroraColors.cobalt
                    : AuroraColors.inkBorderStrong,
                width: highlight
                    ? AuroraBorders.emphasis
                    : AuroraBorders.regular,
              ),
            ),
      child: fill
          ? Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: AuroraColors.cobalt),
                  child: SizedBox.expand(),
                ),
              ),
            )
          : null,
    );
  }
}
