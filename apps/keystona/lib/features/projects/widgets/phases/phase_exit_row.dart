import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';

/// Wraps a phase row so it plays the B9 exit (slide out, fade, collapse)
/// when [exiting] turns true, then calls [onExited]. When [exiting] turns
/// false again (the delete failed) the row comes back.
class PhaseExitRow extends StatefulWidget {
  const PhaseExitRow({
    super.key,
    required this.exiting,
    required this.onExited,
    required this.child,
  });

  final bool exiting;

  /// Runs once the row is fully gone; the caller removes it from the list.
  final VoidCallback onExited;
  final Widget child;

  @override
  State<PhaseExitRow> createState() => _PhaseExitRowState();
}

class _PhaseExitRowState extends State<PhaseExitRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.exiting) {
      widget.onExited();
    }
  }

  @override
  void didUpdateWidget(PhaseExitRow old) {
    super.didUpdateWidget(old);
    if (old.exiting == widget.exiting) return;
    if (widget.exiting) {
      _controller.duration = AuroraMotion.of(context).animates()
          ? AuroraMotionRows.exit
          : AuroraMotion.fade;
      _controller.forward(from: 0);
    } else {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AuroraRowExit(animation: _controller, child: widget.child);
}
