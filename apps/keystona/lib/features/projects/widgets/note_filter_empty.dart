import 'package:flutter/material.dart';

import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_typography.dart';

/// "No notes with photos yet." Its space grows and shrinks with the
/// C9 re-sort (400 ms `out`), so the rows and the footer below it move
/// together instead of jumping (same approach as Docs, Expiring). Appearing,
/// the line fades in after the rows have faded out (100 ms later, 300 ms); disappearing it fades out in
/// 150 ms. Reduce Motion: the space switches at once and the line crossfades
/// in 150 ms.
class NoteFilterEmpty extends StatefulWidget {
  const NoteFilterEmpty({
    super.key,
    required this.visible,
    required this.message,
  });

  final bool visible;

  /// Kept on screen while the line fades out, so it never changes mid-fade.
  final String message;

  @override
  State<NoteFilterEmpty> createState() => _NoteFilterEmptyState();
}

class _NoteFilterEmptyState extends State<NoteFilterEmpty>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionControls.resortSlide,
    value: widget.visible ? 1 : 0,
  );
  late String _message = widget.message;

  @override
  void didUpdateWidget(NoteFilterEmpty old) {
    super.didUpdateWidget(old);
    if (widget.visible) _message = widget.message;
    if (old.visible == widget.visible) return;
    if (widget.visible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static final double _slideMs = AuroraMotionControls.resortSlide.inMilliseconds
      .toDouble();

  /// Opacity from the controller's progress: in over 300 ms after a 100 ms
  /// delay, out over the first 150 ms of the reverse.
  double _opacity(double v, bool reduce) {
    if (reduce) return v;
    if (widget.visible) {
      final start = AuroraMotionControls.resortFadeInDelay.inMilliseconds;
      final length = AuroraMotionControls.resortFadeIn.inMilliseconds;
      return AuroraMotion.out.transform(
        ((v * _slideMs - start) / length).clamp(0.0, 1.0),
      );
    }
    final length = AuroraMotionControls.resortFadeOut.inMilliseconds;
    return AuroraMotion.out.transform(
      (1 - (1 - v) * _slideMs / length).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = !AuroraMotion.of(context).animates();
    _controller.duration = reduce
        ? AuroraMotion.fade
        : AuroraMotionControls.resortSlide;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        if (v == 0) return const SizedBox.shrink();
        final size = reduce ? 1.0 : AuroraMotion.out.transform(v);
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: size,
            child: Opacity(
              opacity: _opacity(v, reduce),
              child: Text(_message, style: AuroraType.body),
            ),
          ),
        );
      },
    );
  }
}
