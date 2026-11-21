import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';

/// One controller per screen for the content reveal (C10): each
/// [AuroraRevealItem] below fades up on its own interval of it, 70 ms apart,
/// the first 50 ms after the skeleton starts to fade.
///
/// With [play] false (data was already there) everything is at rest.
class AuroraRevealGroup extends StatefulWidget {
  const AuroraRevealGroup({super.key, required this.child, this.play = true});

  final Widget child;
  final bool play;

  @override
  State<AuroraRevealGroup> createState() => _AuroraRevealGroupState();
}

class _AuroraRevealGroupState extends State<AuroraRevealGroup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionLoad.revealTotal,
    value: widget.play ? 0 : 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.play) return;
    _started = true;
    // Reduce Motion: one crossfade instead of the staggered rise.
    _controller.duration = AuroraMotion.of(
      context,
    ).duration(AuroraMotionLoad.revealTotal);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _RevealInherited(animation: _controller, child: widget.child);
}

class _RevealInherited extends InheritedWidget {
  const _RevealInherited({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_RevealInherited old) => animation != old.animation;
}

/// A block of a screen that fades up with the nearest [AuroraRevealGroup].
/// [index] is its place top to bottom; the stagger stops at the 8th block.
/// Outside a group it renders [child] as is.
class AuroraRevealItem extends StatelessWidget {
  const AuroraRevealItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final group = context
        .dependOnInheritedWidgetOfExactType<_RevealInherited>();
    if (group == null) return child;
    final motion = AuroraMotion.of(context);
    if (!motion.animates()) {
      return FadeTransition(opacity: group.animation, child: child);
    }
    final total = AuroraMotionLoad.revealTotal.inMicroseconds;
    final begin =
        (AuroraMotionLoad.revealFirstDelay +
                AuroraMotionLoad.revealStep *
                    index.clamp(0, AuroraMotionLoad.revealMaxIndex))
            .inMicroseconds /
        total;
    final end = begin + AuroraMotionLoad.revealBlock.inMicroseconds / total;
    final progress = CurvedAnimation(
      parent: group.animation,
      curve: Interval(begin, end.clamp(0.0, 1.0), curve: AuroraMotion.out),
    );
    final rise = context.aurora.of(AuroraMotionLoad.revealRise);
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (context, child) => Opacity(
        opacity: progress.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, rise * (1 - progress.value)),
          child: child,
        ),
      ),
    );
  }
}

/// Shows [skeleton] while [loading]. When it flips to false the skeleton stays
/// on top and fades out (250 ms, standard curve; the Reduce Motion crossfade)
/// while [child] reveals beneath it inside its own [AuroraRevealGroup]. If it
/// was never loading, [child] is shown at rest.
class AuroraSkeletonSwitcher extends StatefulWidget {
  const AuroraSkeletonSwitcher({
    super.key,
    required this.loading,
    required this.skeleton,
    required this.child,
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;

  @override
  State<AuroraSkeletonSwitcher> createState() => _AuroraSkeletonSwitcherState();
}

class _AuroraSkeletonSwitcherState extends State<AuroraSkeletonSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AuroraMotionLoad.skeletonFadeOut,
  );
  late final Animation<double> _skeletonOpacity = ReverseAnimation(
    CurvedAnimation(parent: _fade, curve: AuroraMotionLoad.standardCurve),
  );

  /// True once data arrived after a loading phase: the reveal plays.
  bool _revealing = false;
  bool _fadingSkeleton = false;

  @override
  void initState() {
    super.initState();
    _fade.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _fadingSkeleton = false);
      }
    });
  }

  @override
  void didUpdateWidget(AuroraSkeletonSwitcher old) {
    super.didUpdateWidget(old);
    if (old.loading && !widget.loading) {
      _revealing = true;
      _fadingSkeleton = true;
      _fade.duration = AuroraMotion.of(
        context,
      ).duration(AuroraMotionLoad.skeletonFadeOut);
      _fade.forward(from: 0);
    } else if (!old.loading && widget.loading) {
      // Loading again (a retry): back to the skeleton, no stale reveal.
      _revealing = false;
      _fadingSkeleton = false;
      _fade.value = 0;
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return KeyedSubtree(
        key: const ValueKey('loading'),
        child: widget.skeleton,
      );
    }
    final content = AuroraRevealGroup(play: _revealing, child: widget.child);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        content,
        if (_fadingSkeleton)
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: _skeletonOpacity,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: widget.skeleton,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
