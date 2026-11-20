import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';
import 'aurora_flat_route.dart';

/// B5: onboarding steps. A horizontal shared axis over [AuroraMotion.step]:
/// new content comes in from the right with a slight fade; going back to an
/// earlier step reverses (it comes in from the left, and a pop slides out to
/// the right). Reduce Motion: a crossfade.
class AuroraStepPage<T> extends Page<T> {
  const AuroraStepPage({
    super.key,
    required this.child,
    required this.index,
    super.name,
  });

  final Widget child;

  /// Position of this step in the flow; a lower index than the previous step
  /// reads as going back.
  final int index;

  static int? _lastIndex;

  /// Forget the last step (tests).
  @visibleForTesting
  static void debugReset() => _lastIndex = null;

  @override
  Route<T> createRoute(BuildContext context) {
    final previous = _lastIndex;
    _lastIndex = index;
    final dir = previous != null && index < previous ? -1.0 : 1.0;
    return _StepRoute<T>(this, dir, previous);
  }
}

class _StepRoute<T> extends AuroraFlatRoute<T> {
  _StepRoute(AuroraStepPage<T> page, this.direction, this._previous)
    : _index = page.index,
      super(
        page: page,
        child: page.child,
        duration: AuroraMotion.step,
        reverseDuration: AuroraMotion.step,
        transition: (context, animation, secondary, child, reduce) =>
            _transition(direction, animation, secondary, child, reduce),
      );

  final double direction;
  final int? _previous;
  final int _index;

  @override
  void dispose() {
    if (AuroraStepPage._lastIndex == _index) {
      AuroraStepPage._lastIndex = _previous;
    }
    super.dispose();
  }
}

Widget _transition(
  double direction,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
  bool reduce,
) {
  if (reduce) return auroraFade(animation, child);
  final inCurve = animation.drive(CurveTween(curve: AuroraMotion.out));
  final outCurve = secondary.drive(CurveTween(curve: AuroraMotion.out));
  final fade = animation.drive(
    CurveTween(curve: const Interval(0, AuroraMotion.stepFadeEnd)),
  );
  return SlideTransition(
    // The page beneath drifts the opposite way while a step covers it.
    position: outCurve.drive(
      Tween<Offset>(
        begin: Offset.zero,
        end: Offset(-direction * AuroraMotion.stepShift, 0),
      ),
    ),
    child: FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: inCurve.drive(
          Tween<Offset>(
            begin: Offset(direction * AuroraMotion.stepShift, 0),
            end: Offset.zero,
          ),
        ),
        child: child,
      ),
    ),
  );
}

/// The same step transition for a stage switch inside one screen (the scan
/// flow). Direction follows [index]: a higher one comes in from the right.
class AuroraStepSwitcher extends StatefulWidget {
  const AuroraStepSwitcher({
    super.key,
    required this.stepKey,
    required this.index,
    required this.child,
  });

  final Object stepKey;
  final int index;
  final Widget child;

  @override
  State<AuroraStepSwitcher> createState() => _AuroraStepSwitcherState();
}

class _AuroraStepSwitcherState extends State<AuroraStepSwitcher> {
  double _direction = 1;

  @override
  void didUpdateWidget(AuroraStepSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _direction = widget.index > old.index ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = AuroraMotion.of(context);
    final key = ValueKey<Object>(widget.stepKey);
    return AnimatedSwitcher(
      duration: motion.duration(AuroraMotion.step),
      switchInCurve: AuroraMotion.out,
      switchOutCurve: AuroraMotion.out,
      transitionBuilder: (child, animation) {
        if (motion.reduceMotion) {
          return FadeTransition(opacity: animation, child: child);
        }
        final incoming = child.key == key;
        // Incoming travels from its side to rest; outgoing travels the other
        // way (its animation runs 1 -> 0, so the sign flips).
        final sign = incoming ? _direction : -_direction;
        return FadeTransition(
          opacity: animation,
          child: AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (_, c) => FractionalTranslation(
              translation: Offset(
                sign * AuroraMotion.stepShift * (1 - animation.value),
                0,
              ),
              child: c,
            ),
          ),
        );
      },
      child: KeyedSubtree(key: key, child: widget.child),
    );
  }
}
