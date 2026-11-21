import 'package:flutter/material.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_radius.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_shadows.dart';
import '../../theme/aurora_sizes.dart';
import '../../theme/aurora_spacing.dart';
import '../../theme/aurora_typography.dart';
import 'aurora_pressable.dart';

/// Aurora switch — 51x31 track, 27 knob, cobalt when on, ink 16% when off.
/// C13 (board MmControls): the track changes colour in 200 ms and the knob
/// first stretches 7 px toward its travel direction (100 ms `out`), then slides
/// to the other end while shrinking back (140 ms standard curve), 240 ms in
/// all (the spec says 220; the board wins). Reduce Motion: the knob jumps and
/// the track crossfades.
class AuroraSwitch extends StatefulWidget {
  const AuroraSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<AuroraSwitch> createState() => _AuroraSwitchState();
}

class _AuroraSwitchState extends State<AuroraSwitch>
    with SingleTickerProviderStateMixin {
  static final Duration _total =
      AuroraMotionControls.switchStretch + AuroraMotionControls.switchSlide;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
    value: 1,
  );

  /// Knob edges (left, right) at the start of the current run, and the
  /// direction it travels, in track-inner logical px (unscaled).
  double _fromLeft = 0;
  double _fromRight = 0;
  bool _toRight = false;

  double get _inner => AuroraSizes.switchWidth - 2 * AuroraSizes.switchInset;
  double get _knob => AuroraSizes.switchKnob;

  @override
  void initState() {
    super.initState();
    _toRight = widget.value;
    _fromLeft = widget.value ? _inner - _knob : 0;
    _fromRight = widget.value ? _inner : _knob;
  }

  /// Knob (left, right) edges at [ms] into the run.
  (double, double) _edges(double ms) {
    final stretchMs = AuroraMotionControls.switchStretch.inMilliseconds;
    final slideMs = AuroraMotionControls.switchSlide.inMilliseconds;
    final extra = AuroraMotionControls.switchStretchExtra;
    final toLeft = _toRight ? _inner - _knob : 0.0;
    final toRightEdge = _toRight ? _inner : _knob;
    if (ms >= stretchMs + slideMs) return (toLeft, toRightEdge);
    final lead0 = _toRight ? _fromRight : _fromLeft;
    final trail0 = _toRight ? _fromLeft : _fromRight;
    final dir = _toRight ? 1.0 : -1.0;
    final leadTarget = _toRight ? toRightEdge : toLeft;
    final trailTarget = _toRight ? toLeft : toRightEdge;
    double lead;
    double trail;
    if (ms < stretchMs) {
      final t = AuroraMotion.out.transform(ms / stretchMs);
      lead = lead0 + dir * extra * t;
      trail = trail0;
    } else {
      final t = AuroraMotionControls.standard.transform(
        (ms - stretchMs) / slideMs,
      );
      lead = _lerp(lead0 + dir * extra, leadTarget, t);
      trail = _lerp(trail0, trailTarget, t);
    }
    return _toRight ? (trail, lead) : (lead, trail);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void didUpdateWidget(AuroraSwitch old) {
    super.didUpdateWidget(old);
    if (old.value == widget.value) return;
    final (l, r) = _edges(_controller.value * _total.inMilliseconds);
    _fromLeft = l;
    _fromRight = r;
    _toRight = widget.value;
    if (AuroraMotion.of(context).animates()) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final changed = widget.onChanged;
    final motion = AuroraMotion.of(context);
    final knob = Container(
      width: a.of(_knob),
      height: a.of(AuroraSizes.switchKnob),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        shape: BoxShape.circle,
        boxShadow: AuroraShadows.knob,
      ),
    );
    return Semantics(
      toggled: widget.value,
      label: widget.semanticLabel,
      child: AuroraPressable(
        onTap: changed == null ? null : () => changed(!widget.value),
        enforceTouchTarget: true,
        child: AnimatedContainer(
          duration: motion.duration(AuroraMotionControls.switchTrack),
          curve: AuroraMotion.out,
          width: a.of(AuroraSizes.switchWidth),
          height: a.of(AuroraSizes.switchHeight),
          padding: EdgeInsets.all(a.of(AuroraSizes.switchInset)),
          decoration: BoxDecoration(
            color: widget.value
                ? AuroraColors.cobalt
                : AuroraColors.inkTrackOff,
            borderRadius: AuroraRadius.full,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedBuilder(
              animation: _controller,
              child: knob,
              builder: (context, child) {
                final (left, right) = _edges(
                  _controller.value * _total.inMilliseconds,
                );
                final scaleX = (right - left) / _knob;
                return Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..translateByDouble(a.of(left), 0, 0, 1)
                    ..scaleByDouble(scaleX, 1, 1, 1),
                  child: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Switch row — paper with a 1 pt ink 12% border (no tinted fill): label and
/// optional uppercase helper on the left, [AuroraSwitch] on the right.
class AuroraToggleRow extends StatelessWidget {
  const AuroraToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  final String label;

  /// Rendered uppercase below the label.
  final String? helperText;

  final bool value;
  final void Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraSizes.minTouch),
      ),
      padding: a.symmetric(
        horizontal: AuroraSpacing.space6,
        vertical: AuroraSpacing.space5,
      ),
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AuroraType.h3),
                if (helperText != null) ...[
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(helperText!.toUpperCase(), style: AuroraType.helper),
                ],
              ],
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          AuroraSwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: label,
          ),
        ],
      ),
    );
  }
}
