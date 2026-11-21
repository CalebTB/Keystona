import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';
import '../../theme/aurora_sizes.dart';

/// Internal tap surface shared by the Aurora widgets (not exported from the
/// barrel). Aurora has no Material ripple: a press scales the surface down
/// ([AuroraMotion.pressScale], or [AuroraMotion.pressScaleCircle] for a circle
/// button) in [AuroraMotion.press] on the `out` curve. Transform only, so a
/// press never relayouts.
///
/// [enforceTouchTarget] grows the layout box to the 44 pt minimum while the
/// child keeps its drawn size, centered inside it.
class AuroraPressable extends StatefulWidget {
  const AuroraPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.enforceTouchTarget = false,
    this.circle = false,
    this.squeeze = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final bool? selected;
  final bool enforceTouchTarget;

  /// A circle button: presses to [AuroraMotion.pressScaleCircle].
  final bool circle;

  /// C13 stepper buttons: a tap squeezes the surface to
  /// [AuroraMotionControls.squeezeScale] in 60 ms and back in 120 ms (it
  /// holds while pressed), instead of the usual press scale. Reduce Motion:
  /// no squeeze.
  final bool squeeze;

  @override
  State<AuroraPressable> createState() => _AuroraPressableState();
}

class _AuroraPressableState extends State<AuroraPressable> {
  bool _pressed = false;

  /// Squeeze only: when the press began, so a quick tap still holds the
  /// squeeze for its full 60 ms before it springs back.
  Timer? _release;

  void _setPressed(bool value) {
    if (widget.squeeze && !value && _pressed) {
      _release?.cancel();
      _release = Timer(AuroraMotionControls.squeezeIn, () {
        if (mounted) setState(() => _pressed = false);
      });
      return;
    }
    _release?.cancel();
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final motion = AuroraMotion.of(context);
    final squeeze = widget.squeeze && motion.animates();
    Widget content = AnimatedScale(
      scale: _pressed
          ? (squeeze
                ? AuroraMotionControls.squeezeScale
                : widget.circle
                ? AuroraMotion.pressScaleCircle
                : AuroraMotion.pressScale)
          : 1,
      duration: squeeze
          ? (_pressed
                ? AuroraMotionControls.squeezeIn
                : AuroraMotionControls.squeezeOut)
          : motion.duration(AuroraMotion.press),
      curve: AuroraMotion.out,
      child: widget.child,
    );
    if (widget.enforceTouchTarget) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AuroraSizes.minTouch,
          minHeight: AuroraSizes.minTouch,
        ),
        child: Align(widthFactor: 1, heightFactor: 1, child: content),
      );
    }
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: content,
      ),
    );
  }
}
