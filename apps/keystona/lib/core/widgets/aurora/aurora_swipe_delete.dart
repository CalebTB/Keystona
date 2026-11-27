import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';

import '../../motion/haptics.dart';
import '../../theme/aurora_audit_docs.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_sizes.dart';

/// B9: swipe a row left to delete it (board TrDelete).
///
/// The row follows the finger and reveals a Delete action
/// (`AuroraMotionRows.swipeActionWidth` wide). Releasing past half of it snaps
/// open on `AuroraMotion.spring`, else closed. A swipe past 60% of the row
/// goes straight to [confirm]. A swipe starting within 20 pt of the left
/// screen edge is ignored (swipe-back).
///
/// Tapping Delete (or a full swipe) awaits [confirm], which shows the confirm
/// dialog and returns the choice. On `false` the row springs closed. On `true`
/// it fires the delete haptic, slides out by its width while fading (280 ms),
/// then calls [onDeleted]. The collapse is the list's job (use
/// `AuroraAnimatedRows` and list this row's key in `slidOutKeys`). This widget
/// never touches the backend.
///
/// Reduce Motion: the slide becomes a 150 ms fade. The `Delete` action is also
/// exposed as an accessibility action, since a swipe is not reachable
/// without touch.
class AuroraSwipeToDelete extends StatefulWidget {
  const AuroraSwipeToDelete({
    required super.key,
    required this.child,
    required this.confirm,
    required this.onDeleted,
    this.actionLabel = 'Delete',
  });

  final Widget child;
  final Future<bool> Function() confirm;
  final VoidCallback onDeleted;
  final String actionLabel;

  @override
  State<AuroraSwipeToDelete> createState() => _AuroraSwipeToDeleteState();
}

class _AuroraSwipeToDeleteState extends State<AuroraSwipeToDelete>
    with TickerProviderStateMixin {
  // The row's horizontal offset in px (0 closed, negative open), unbounded
  // so the spring can overshoot.
  late final AnimationController _x;
  // The delete slide-out / fade, 0 to 1.
  late final AnimationController _out;

  double _width = 0;
  double _from = 0;
  bool _ignoring = false;
  bool _busy = false;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _x = AnimationController.unbounded(vsync: this);
    _out = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _x.dispose();
    _out.dispose();
    super.dispose();
  }

  double _action(BuildContext context) =>
      context.aurora.of(AuroraMotionRows.swipeActionWidth);

  void _settle(double target, {double velocity = 0}) {
    _open = target != 0;
    setState(() {});
    if (!AuroraMotion.of(context).animates()) {
      _x.value = target;
      return;
    }
    _x.animateWith(
      SpringSimulation(AuroraMotion.spring, _x.value, target, velocity),
    );
  }

  void _onStart(DragStartDetails d) {
    final guard = context.aurora.of(AuroraMotionRows.swipeEdgeGuard);
    _ignoring = _busy || d.globalPosition.dx < guard;
    if (!_ignoring) _x.stop();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_ignoring || _width <= 0) return;
    _x.value = (_x.value + d.delta.dx).clamp(-_width, 0.0);
  }

  void _onEnd(DragEndDetails d) {
    if (_ignoring) return;
    final action = _action(context);
    final x = -_x.value;
    if (x > _width * AuroraMotionRows.swipeFullFraction) {
      _request();
    } else if (x > action * AuroraMotionRows.swipeSnapFraction) {
      _settle(-action, velocity: d.velocity.pixelsPerSecond.dx);
    } else {
      _settle(0, velocity: d.velocity.pixelsPerSecond.dx);
    }
  }

  Future<void> _request() async {
    if (_busy) return;
    _busy = true;
    var ok = false;
    try {
      ok = await widget.confirm();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      _busy = false;
      _settle(0);
      return;
    }
    AuroraHaptics.medium(context);
    _x.stop();
    _from = _x.value;
    final settings = AuroraMotion.of(context);
    _out.duration = settings.duration(AuroraMotionRows.slideOut);
    await _out.forward(from: 0);
    if (!mounted) return;
    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final animates = AuroraMotion.of(context).animates();
    final slide = _out.drive(CurveTween(curve: AuroraMotion.inn));
    final label = AuroraAuditDocs.swipeDeleteLabel;
    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return Semantics(
          customSemanticsActions: {
            CustomSemanticsAction(label: widget.actionLabel): _request,
          },
          child: ClipRect(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: _onStart,
              onHorizontalDragUpdate: _onUpdate,
              onHorizontalDragEnd: _onEnd,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _x,
                      builder: (context, _) {
                        final revealed = -_x.value;
                        if (revealed <= 0) return const SizedBox.shrink();
                        final w = revealed < _action(context)
                            ? _action(context)
                            : revealed;
                        return Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _request,
                            child: ClipRect(
                              child: SizedBox(
                                width: revealed,
                                height: double.infinity,
                                child: ColoredBox(
                                  color: AuroraColors.coralDeep,
                                  child: OverflowBox(
                                    alignment: Alignment.centerLeft,
                                    minWidth: w,
                                    maxWidth: w,
                                    child: Center(
                                      child: ExcludeSemantics(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              CupertinoIcons.trash,
                                              size: context.aurora.of(
                                                AuroraIconSizes.md,
                                              ),
                                              color: AuroraColors.paper,
                                            ),
                                            SizedBox(
                                              height: context.aurora.of(
                                                AuroraAuditDocs.swipeDeleteGap,
                                              ),
                                            ),
                                            Text(
                                              widget.actionLabel,
                                              maxLines: 1,
                                              softWrap: false,
                                              style: label,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  AnimatedBuilder(
                    animation: Listenable.merge([_x, _out]),
                    child: GestureDetector(
                      onTap: _open ? () => _settle(0) : null,
                      child: IgnorePointer(
                        ignoring: _open,
                        child: widget.child,
                      ),
                    ),
                    builder: (context, child) {
                      final t = slide.value;
                      final dx = animates
                          ? _x.value + (-_width - _from) * t
                          : _x.value;
                      final fade = 1 - t;
                      return Opacity(
                        opacity: fade,
                        child: Transform.translate(
                          offset: Offset(dx, 0),
                          child: child,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
