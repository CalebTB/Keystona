import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// C13 stepper: a number whose digits roll one digit height toward the
/// change (up when [value] grows, down when it shrinks), 300 ms `out`
/// (board MmControls). One clipped column per place; only the digits that
/// change move, and the glyphs are laid out once (the roll is a transform).
///
/// Semantics announce the final value only. Reduce Motion: the new number
/// replaces the old at once.
class AuroraOdometer extends StatefulWidget {
  const AuroraOdometer({
    super.key,
    required this.value,
    required this.style,
    this.prefix,
    this.suffix,
    this.format,
  });

  final int value;
  final TextStyle style;
  final String? prefix;
  final String? suffix;

  /// Formats [value] for display, e.g. with thousands separators. Defaults
  /// to the plain integer.
  final String Function(int value)? format;

  @override
  State<AuroraOdometer> createState() => _AuroraOdometerState();
}

class _AuroraOdometerState extends State<AuroraOdometer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionControls.roll,
    value: 1,
  );
  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      // Settled: drop the old glyphs so only the number stays in the tree.
      if (status == AnimationStatus.completed && _old != _new && mounted) {
        setState(() => _old = _new);
      }
    });
  }

  late String _old = _text(widget.value);
  late String _new = _text(widget.value);
  bool _up = true;

  String _text(int v) => widget.format?.call(v) ?? '$v';

  @override
  void didUpdateWidget(AuroraOdometer old) {
    super.didUpdateWidget(old);
    final next = _text(widget.value);
    if (next == _new) return;
    _old = _new;
    _new = next;
    _up = widget.value >= old.value;
    if (AuroraMotion.of(context).animates()) {
      _controller.forward(from: 0);
    } else {
      _old = _new;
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
    final style = widget.style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final finalText = '${widget.prefix ?? ''}$_new${widget.suffix ?? ''}';
    // Align places from the right so tens line up with tens.
    final width = _old.length > _new.length ? _old.length : _new.length;
    final oldPad = _old.padLeft(width, '\u0000');
    final newPad = _new.padLeft(width, '\u0000');
    return Semantics(
      label: finalText,
      excludeSemantics: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.prefix != null) Text(widget.prefix!, style: style),
            for (var i = 0; i < width; i++)
              _Place(
                key: ValueKey<int>(width - i),
                from: oldPad[i],
                to: newPad[i],
                up: _up,
                animation: _controller,
                style: style,
              ),
            if (widget.suffix != null) Text(widget.suffix!, style: style),
          ],
        ),
      ),
    );
  }
}

/// One place: the old glyph and the new one stacked, the pair shifted by
/// whole glyph heights with a transform inside a clip.
class _Place extends StatelessWidget {
  const _Place({
    super.key,
    required this.from,
    required this.to,
    required this.up,
    required this.animation,
    required this.style,
  });

  final String from;
  final String to;
  final bool up;
  final Animation<double> animation;
  final TextStyle style;

  static const String _blank = '\u0000';

  Widget _glyph(String c) =>
      c == _blank ? const SizedBox.shrink() : Text(c, style: style);

  @override
  Widget build(BuildContext context) {
    // The ruler gives the place its width and height (a "0" is as wide as any
    // tabular digit); it is the only thing that takes layout space.
    final ruler = Visibility.maintain(
      visible: false,
      child: Text('0', style: style),
    );
    if (from == to) {
      return Stack(
        children: [
          ruler,
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: to == _blank
                  ? const SizedBox.shrink()
                  : Text(to, style: style),
            ),
          ),
        ],
      );
    }
    return ClipRect(
      child: Stack(
        children: [
          ruler,
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final pair = OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: h * 2,
                  child: SizedBox(
                    height: h * 2,
                    child: Column(
                      children: [
                        SizedBox(
                          height: h,
                          child: Center(child: _glyph(up ? from : to)),
                        ),
                        SizedBox(
                          height: h,
                          child: Center(child: _glyph(up ? to : from)),
                        ),
                      ],
                    ),
                  ),
                );
                return AnimatedBuilder(
                  animation: animation,
                  child: pair,
                  builder: (context, child) {
                    final t = AuroraMotion.out.transform(animation.value);
                    // Up: the pair [old, new] moves up by one glyph.
                    // Down: the pair [new, old] moves down by one glyph.
                    final dy = up ? -h * t : -h * (1 - t);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
