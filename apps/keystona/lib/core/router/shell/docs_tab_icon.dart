import 'package:flutter/material.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_typography.dart';
import 'shell_copy.dart';

/// The Docs tab icon with C4's bump and badge (MmScan d8, d9): the icon grows
/// to 1.3 and settles when [bumpToken] changes, and an ink count badge pops in
/// at its top right while [badge] is above zero. Reduce Motion: no bump, the
/// badge just appears.
class DocsTabIcon extends StatefulWidget {
  const DocsTabIcon({
    super.key,
    required this.badge,
    required this.bumpToken,
    required this.child,
  });

  final int badge;
  final int bumpToken;
  final Widget child;

  @override
  State<DocsTabIcon> createState() => _DocsTabIconState();
}

class _DocsTabIconState extends State<DocsTabIcon>
    with TickerProviderStateMixin {
  late final AnimationController _bump;
  late final AnimationController _pop;

  @override
  void initState() {
    super.initState();
    _bump = AnimationController(vsync: this);
    _pop = AnimationController(vsync: this, value: widget.badge > 0 ? 1 : 0);
  }

  @override
  void didUpdateWidget(DocsTabIcon old) {
    super.didUpdateWidget(old);
    final animates = AuroraMotion.of(context).animates();
    if (widget.bumpToken != old.bumpToken && animates) _playBump();
    if (widget.badge > 0 && old.badge == 0) {
      if (animates) {
        _pop.animateTo(
          1,
          duration: AuroraMotionShell.badgePop,
          curve: AuroraMotion.overshoot,
        );
      } else {
        _pop.value = 1;
      }
    } else if (widget.badge == 0) {
      _pop.value = 0;
    }
  }

  Future<void> _playBump() async {
    await _bump.animateTo(
      1,
      duration: AuroraMotionShell.bumpUp,
      curve: AuroraMotion.out,
    );
    if (!mounted) return;
    await _bump.animateTo(
      0,
      duration: AuroraMotionShell.bumpDown,
      curve: AuroraMotion.overshoot,
    );
  }

  @override
  void dispose() {
    _bump.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _bump,
          builder: (_, child) => Transform.scale(
            scale: 1 + _bump.value * (AuroraMotionShell.bumpScale - 1),
            child: child,
          ),
          child: widget.child,
        ),
        if (widget.badge > 0)
          Positioned(
            right: -a.of(AuroraMotionShell.badgeOutsetRight),
            top: -a.of(AuroraMotionShell.badgeOutsetTop),
            child: AnimatedBuilder(
              animation: _pop,
              builder: (_, child) =>
                  Transform.scale(scale: _pop.value, child: child),
              child: Semantics(
                label: ShellCopy.newDocuments(widget.badge),
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: a.of(AuroraMotionShell.badgeSize),
                    minHeight: a.of(AuroraMotionShell.badgeSize),
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AuroraColors.ink,
                    borderRadius: BorderRadius.circular(
                      a.of(AuroraMotionShell.badgeSize) / 2,
                    ),
                    border: Border.all(
                      color: AuroraColors.paper,
                      width: a.of(AuroraMotionShell.badgeRing),
                    ),
                  ),
                  child: Text(
                    '${widget.badge}',
                    style: AuroraType.tabLabel.copyWith(
                      fontSize: a.of(AuroraMotionShell.badgeFont),
                      fontWeight: FontWeight.w800,
                      color: AuroraColors.paper,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
