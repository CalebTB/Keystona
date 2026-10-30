import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_c.dart';

/// Where the three-stage completion is: the check (elastic), the dim and
/// strikethrough, and the collapse.
class CompletionProgress {
  const CompletionProgress({
    required this.active,
    required this.check,
    required this.dim,
  });

  static const CompletionProgress idle = CompletionProgress(
    active: false,
    check: 0,
    dim: 0,
  );

  /// True from the tap until the item is gone.
  final bool active;

  /// Scale of the green check (overshoots 1 on the elastic curve).
  final double check;

  /// 0..1 of the dim and strikethrough.
  final double dim;
}

/// Plays check, dim, collapse over [builder]'s content when [completing]
/// turns true, then calls [onCompleted]. Setting [completing] back to false
/// (a failed write) brings the content back. With reduced motion it just
/// calls [onCompleted].
class CompletionCollapse extends StatefulWidget {
  const CompletionCollapse({
    super.key,
    required this.completing,
    required this.onCompleted,
    required this.builder,
  });

  final bool completing;
  final VoidCallback onCompleted;
  final Widget Function(BuildContext context, CompletionProgress progress)
  builder;

  @override
  State<CompletionCollapse> createState() => _CompletionCollapseState();
}

class _CompletionCollapseState extends State<CompletionCollapse>
    with SingleTickerProviderStateMixin {
  static final Duration _total =
      AuroraHomeTabCDurations.check +
      AuroraHomeTabCDurations.dim +
      AuroraHomeTabCDurations.collapse;

  late final AnimationController _controller;
  late final Animation<double> _check;
  late final Animation<double> _dim;
  late final Animation<double> _size;

  @override
  void initState() {
    super.initState();
    final checkEnd =
        AuroraHomeTabCDurations.check.inMilliseconds / _total.inMilliseconds;
    final dimEnd =
        (AuroraHomeTabCDurations.check + AuroraHomeTabCDurations.dim)
            .inMilliseconds /
        _total.inMilliseconds;
    _controller = AnimationController(vsync: this, duration: _total)
      ..addStatusListener(_onStatus);
    _check = CurvedAnimation(
      parent: _controller,
      curve: Interval(0, checkEnd, curve: Curves.elasticOut),
    );
    _dim = CurvedAnimation(
      parent: _controller,
      curve: Interval(checkEnd, dimEnd),
    );
    _size = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(dimEnd, 1, curve: Curves.easeInOut),
      ),
    );
    if (widget.completing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) widget.onCompleted();
  }

  void _start() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onCompleted();
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(CompletionCollapse old) {
    super.didUpdateWidget(old);
    if (widget.completing && !old.completing) _start();
    if (!widget.completing && old.completing) _controller.reset();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = widget.completing
            ? CompletionProgress(
                active: true,
                check: _check.value,
                dim: _dim.value,
              )
            : CompletionProgress.idle;
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: widget.completing ? _size.value : 1,
            child: widget.builder(context, progress),
          ),
        );
      },
    );
  }
}
