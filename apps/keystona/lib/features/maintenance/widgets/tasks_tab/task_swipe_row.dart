import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import 'task_swipe_copy.dart';

/// C7 swipe on a task row (board MmSwipeTask). Right: a lime "Done" follows
/// the finger, the icon pops past the line (haptic), and on release the row
/// flies off, the list closes up, then [onDone] runs (the caller writes and
/// shows the 5 s Undo). Left: an amber "Snooze"; past the line the row
/// springs back and [onSnooze] opens the picker. A custom gesture with a
/// spring seeded with the release velocity, not a Dismissible: task rows do
/// not delete by swipe.
///
/// Reduce Motion: no fly, spring or fold; the row just acts.
class TaskSwipeRow extends StatefulWidget {
  const TaskSwipeRow({
    super.key,
    required this.child,
    required this.onDone,
    required this.onSnooze,
    this.enabled = true,
    this.instant = false,
  });

  final Widget child;

  /// Called once the row has flown off and the list has closed.
  final Future<void> Function() onDone;

  /// Called when a left swipe is released past the line.
  final VoidCallback onSnooze;
  final bool enabled;

  /// The row stays in place when done (offline: it waits for the sync), so
  /// it does not fly off or fold.
  final bool instant;

  @override
  State<TaskSwipeRow> createState() => _TaskSwipeRowState();
}

class _TaskSwipeRowState extends State<TaskSwipeRow>
    with TickerProviderStateMixin {
  /// The row's horizontal offset in logical pixels (right is positive).
  late final AnimationController _x;
  late final AnimationController _pop;
  late final AnimationController _fold;

  double _width = 0;
  bool _crossed = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _x = AnimationController.unbounded(vsync: this)
      ..addListener(() => setState(() {}));
    _pop = AnimationController(
      vsync: this,
      duration: AuroraMotionTasks.swipeIconPop,
    )..addListener(() => setState(() {}));
    _fold = AnimationController(
      vsync: this,
      duration: AuroraMotionTasks.swipeClose,
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _x.dispose();
    _pop.dispose();
    _fold.dispose();
    super.dispose();
  }

  bool get _animates => AuroraMotion.of(context).animates();

  double get _line => _width * AuroraMotionTasks.swipeThreshold;

  void _update(DragUpdateDetails d) {
    if (_leaving) return;
    final reach = context.aurora.of(AuroraMotionTasks.swipeSnoozeReach);
    _x.value = (_x.value + d.delta.dx).clamp(-reach, _width);
    final crossed = _x.value.abs() >= _line;
    if (crossed == _crossed) return;
    _crossed = crossed;
    if (crossed) {
      AuroraHaptics.selection(context);
      if (_animates) _pop.animateTo(1, curve: AuroraMotion.overshoot);
    } else {
      _pop.reverse();
    }
  }

  void _end(DragEndDetails d) {
    if (_leaving) return;
    final velocity = d.primaryVelocity ?? 0;
    final x = _x.value;
    if (x > 0 && _crossed) {
      _done();
    } else if (x < 0 && _crossed) {
      _springBack(velocity);
      widget.onSnooze();
    } else {
      _springBack(velocity);
    }
  }

  void _springBack(double velocity) {
    _crossed = false;
    _pop.value = 0;
    if (!_animates) {
      _x.value = 0;
      return;
    }
    _x.animateWith(
      SpringSimulation(AuroraMotion.spring, _x.value, 0, velocity),
    );
  }

  Future<void> _done() async {
    _leaving = true;
    AuroraHaptics.success(context);
    if (_animates && !widget.instant) {
      await _x.animateTo(
        _width,
        duration: AuroraMotionTasks.swipeFlyOff,
        curve: AuroraMotion.inn,
      );
      if (!mounted) return;
      await _fold.forward();
      if (!mounted) return;
    }
    await widget.onDone();
    // The row normally leaves the list with the write; if it did not (the
    // task was not found), it comes back.
    if (!mounted) return;
    _x.value = 0;
    _fold.value = 0;
    _pop.value = 0;
    _crossed = false;
    setState(() => _leaving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final dx = _x.value;
    final factor = 1 - AuroraMotionTasks.standard.transform(_fold.value);
    final snoozing = dx < 0;
    final icon = Transform.scale(
      scale: Tween<double>(
        begin: AuroraMotionTasks.swipeIconRest,
        end: AuroraMotionTasks.swipeIconPopped,
      ).transform(_pop.value),
      child: Icon(
        snoozing ? Icons.snooze : Icons.check_rounded,
        color: snoozing ? AuroraColors.paper : AuroraColors.olive,
      ),
    );
    final a = context.aurora;
    final label = Text(
      snoozing ? TaskSwipeCopy.snooze : TaskSwipeCopy.done,
      style: AuroraType.button.copyWith(
        color: snoozing ? AuroraColors.paper : AuroraColors.olive,
      ),
    );
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: TaskSwipeCopy.done): _done,
        CustomSemanticsAction(label: TaskSwipeCopy.snooze): widget.onSnooze,
      },
      child: ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: factor,
          child: Opacity(
            opacity: factor,
            child: LayoutBuilder(
              builder: (context, constraints) {
                _width = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: _update,
                  onHorizontalDragEnd: _end,
                  child: Stack(
                    children: [
                      if (dx != 0)
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: ColoredBox(
                              color: snoozing
                                  ? AuroraColors.amber
                                  : AuroraColors.lime,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: a.of(AuroraSpacing.space7),
                                ),
                                child: Row(
                                  mainAxisAlignment: snoozing
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  children: [
                                    if (snoozing) ...[
                                      label,
                                      SizedBox(
                                        width: a.of(AuroraSpacing.space2),
                                      ),
                                      icon,
                                    ] else ...[
                                      icon,
                                      SizedBox(
                                        width: a.of(AuroraSpacing.space2),
                                      ),
                                      label,
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Transform.translate(
                        offset: Offset(dx, 0),
                        child: ColoredBox(
                          color: AuroraColors.paper,
                          child: widget.child,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
