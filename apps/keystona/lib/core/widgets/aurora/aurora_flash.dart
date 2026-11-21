import 'package:flutter/material.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';

/// E4: a row that was just added or saved glows lime, then settles.
///
/// Plays once each time [active] turns true (and on mount when it starts
/// true). The lime sits behind [child], so the row stays legible, and it
/// fades to nothing: no tinted fill remains. Under Reduce Motion the lime
/// still shows, as a 150 ms fade.
///
/// [delay] holds the full lime before the fade starts (a row that is still
/// inserting).
class AuroraFlash extends StatefulWidget {
  const AuroraFlash({
    super.key,
    required this.active,
    required this.child,
    this.borderRadius,
    this.delay = Duration.zero,
  });

  final bool active;
  final Widget child;
  final BorderRadius? borderRadius;
  final Duration delay;

  @override
  State<AuroraFlash> createState() => _AuroraFlashState();
}

class _AuroraFlashState extends State<AuroraFlash>
    with SingleTickerProviderStateMixin {
  // Starts finished (no lime); `_play` runs it from 0.
  late final AnimationController _controller;
  late Animation<double> _opacity;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: 1);
    _opacity = const AlwaysStoppedAnimation<double>(0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && widget.active) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(AuroraFlash old) {
    super.didUpdateWidget(old);
    if (!old.active && widget.active) _play();
  }

  void _play() {
    final animates = AuroraMotion.of(context).animates();
    final hold = animates ? widget.delay : Duration.zero;
    final fade = animates ? AuroraMotionRows.flash : AuroraMotion.fade;
    final total = hold + fade;
    _controller.duration = total;
    _opacity = _controller
        .drive(
          CurveTween(
            curve: Interval(
              hold.inMicroseconds / total.inMicroseconds,
              1,
              curve: AuroraMotion.out,
            ),
          ),
        )
        .drive(Tween<double>(begin: 1, end: 0));
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: FadeTransition(
                opacity: _opacity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AuroraColors.lime,
                    borderRadius: widget.borderRadius,
                  ),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
