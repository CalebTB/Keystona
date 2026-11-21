import 'package:flutter/widgets.dart';

import '../../motion/emergency_motion_scope.dart';
import '../../motion/haptics.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';

/// Tells an [AuroraShake] to shake (A6: invalid field). Own it in `State`
/// and dispose it there.
class AuroraShakeController extends ChangeNotifier {
  /// Shakes once (300 ms, ±8 / ±6 / ±2 px) with a warning haptic. Under
  /// Reduce Motion nothing moves; the field's red outline and help line
  /// carry the message.
  void shake() => notifyListeners();
}

/// Shakes [child] sideways when [controller] fires (A6). Transform only, no
/// relayout.
class AuroraShake extends StatefulWidget {
  const AuroraShake({super.key, required this.controller, required this.child});

  final AuroraShakeController controller;
  final Widget child;

  @override
  State<AuroraShake> createState() => _AuroraShakeState();
}

class _AuroraShakeState extends State<AuroraShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AuroraMotion.shake,
  );

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_shake);
  }

  @override
  void didUpdateWidget(AuroraShake old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_shake);
      widget.controller.addListener(_shake);
    }
  }

  void _shake() {
    if (!mounted) return;
    AuroraHaptics.warning(context);
    // R6: Emergency never animates; the red outline and help line remain.
    if (EmergencyMotionScope.isInside(context)) return;
    if (AuroraMotion.of(context).reduceMotion) return;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_shake);
    _c.dispose();
    super.dispose();
  }

  /// Horizontal offset at [t] (0..1): piecewise linear through
  /// [AuroraMotion.shakeOffsets], evenly spaced.
  @visibleForTesting
  static double offsetAt(double t) {
    const o = AuroraMotion.shakeOffsets;
    final x = t.clamp(0.0, 1.0) * (o.length - 1);
    final i = x.floor().clamp(0, o.length - 2);
    return o[i] + (o[i + 1] - o[i]) * (x - i);
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.aurora.factor;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(offsetAt(_c.value) * scale, 0),
        child: child,
      ),
    );
  }
}
