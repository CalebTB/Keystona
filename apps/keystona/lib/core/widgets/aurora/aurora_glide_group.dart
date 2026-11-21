import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import 'aurora_pressable.dart';

/// C13: a single-select row whose selection pill glides and resizes between
/// options (chips, segmented controls). Board MmControls: 250 ms `out`.
///
/// The pill is painted behind the options by the layer that owns them, from
/// the options' rects measured in the same frame, so it never lags a layout.
/// The options draw only their label and border (their fill stays
/// transparent); [itemBuilder] gets the new selection state straight away and
/// should recolour its label with [AuroraGlideLabel].
///
/// Options wrap onto further lines when [wrap] is true. When the pill moves
/// to an option on another line it crossfades instead of gliding. Reduce
/// Motion: always a 150 ms crossfade.
class AuroraGlideGroup<T> extends StatefulWidget {
  const AuroraGlideGroup({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.itemBuilder,
    this.semanticLabelOf,
    this.spacing = 0,
    this.runSpacing = 0,
    this.wrap = true,
    this.pillColor = AuroraColors.ink,
  });

  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;

  /// The option's face. Taps are handled by the group.
  final Widget Function(BuildContext context, T value, bool selected)
  itemBuilder;

  /// Screen-reader label of an option.
  final String Function(T value)? semanticLabelOf;

  /// Gaps, already scaled by the caller (`context.aurora.of`).
  final double spacing;
  final double runSpacing;

  /// True: a [Wrap] of options at their own width, each with a 44 pt touch
  /// target. False: one row of equal-width options (segmented control).
  final bool wrap;

  /// The sliding pill.
  final Color pillColor;

  @override
  State<AuroraGlideGroup<T>> createState() => _AuroraGlideGroupState<T>();
}

class _AuroraGlideGroupState<T> extends State<AuroraGlideGroup<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  final _GlideRegistry _registry = _GlideRegistry();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _option(BuildContext context, T v) {
    final selected = v == widget.selected;
    return AuroraPressable(
      key: ValueKey<T>(v),
      onTap: () => widget.onChanged(v),
      selected: selected,
      semanticLabel: widget.semanticLabelOf?.call(v),
      enforceTouchTarget: widget.wrap,
      child: _GlideSlot(
        registry: _registry,
        id: v as Object,
        child: widget.itemBuilder(context, v, selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = !AuroraMotion.of(context).animates();
    _controller.duration = reduce
        ? AuroraMotion.fade
        : AuroraMotionControls.glide;
    final Widget options = widget.wrap
        ? Wrap(
            spacing: widget.spacing,
            runSpacing: widget.runSpacing,
            children: [for (final v in widget.values) _option(context, v)],
          )
        : Row(
            children: [
              for (var i = 0; i < widget.values.length; i++) ...[
                if (i > 0) SizedBox(width: widget.spacing),
                Expanded(child: _option(context, widget.values[i])),
              ],
            ],
          );
    return _GlideLayer(
      selectedId: widget.selected as Object,
      controller: _controller,
      registry: _registry,
      color: widget.pillColor,
      crossfade: reduce,
      child: RepaintBoundary(child: options),
    );
  }
}

/// A label that swaps colour when its option is selected or deselected
/// (MmControls: the old label starts at the tap, the new one 100 ms later,
/// each over 120 ms). Reduce Motion: one 150 ms crossfade.
class AuroraGlideLabel extends StatefulWidget {
  const AuroraGlideLabel({
    super.key,
    required this.selected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.builder,
  });

  final bool selected;
  final Color selectedColor;
  final Color unselectedColor;
  final Widget Function(BuildContext context, Color color) builder;

  @override
  State<AuroraGlideLabel> createState() => _AuroraGlideLabelState();
}

class _AuroraGlideLabelState extends State<AuroraGlideLabel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _reduce = false;

  static final double _totalMs =
      (AuroraMotionControls.labelSwapDelay + AuroraMotionControls.labelSwap)
          .inMilliseconds
          .toDouble();

  @override
  void didUpdateWidget(AuroraGlideLabel old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _controller.duration = _reduce
          ? AuroraMotion.fade
          : AuroraMotionControls.labelSwapDelay +
                AuroraMotionControls.labelSwap;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _color() {
    final t = _controller.value;
    if (t >= 1) {
      return widget.selected ? widget.selectedColor : widget.unselectedColor;
    }
    final double progress;
    if (_reduce) {
      progress = t;
    } else {
      final ms = t * _totalMs;
      final swap = AuroraMotionControls.labelSwap.inMilliseconds;
      final delay = AuroraMotionControls.labelSwapDelay.inMilliseconds;
      progress = widget.selected
          ? ((ms - delay) / swap).clamp(0.0, 1.0)
          : (ms / swap).clamp(0.0, 1.0);
    }
    final toward = AuroraMotion.out.transform(progress);
    // Selecting moves unselected -> selected; deselecting the reverse.
    return widget.selected
        ? Color.lerp(widget.unselectedColor, widget.selectedColor, toward)!
        : Color.lerp(widget.selectedColor, widget.unselectedColor, toward)!;
  }

  @override
  Widget build(BuildContext context) {
    _reduce = !AuroraMotion.of(context).animates();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _color()),
    );
  }
}

class _GlideRegistry {
  final Map<Object, _RenderGlideSlot> slots = <Object, _RenderGlideSlot>{};
}

class _GlideSlot extends SingleChildRenderObjectWidget {
  const _GlideSlot({
    required this.registry,
    required this.id,
    required super.child,
  });

  final _GlideRegistry registry;
  final Object id;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlideSlot(registry, id);

  @override
  void updateRenderObject(BuildContext context, _RenderGlideSlot renderObject) {
    renderObject
      ..registry = registry
      ..id = id;
  }
}

/// Reports its box to the layer that paints the pill.
class _RenderGlideSlot extends RenderProxyBox {
  _RenderGlideSlot(this.registry, this.id);

  _GlideRegistry registry;
  Object id;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    registry.slots[id] = this;
  }

  @override
  void detach() {
    if (identical(registry.slots[id], this)) registry.slots.remove(id);
    super.detach();
  }
}

class _GlideLayer extends SingleChildRenderObjectWidget {
  const _GlideLayer({
    required this.selectedId,
    required this.controller,
    required this.registry,
    required this.color,
    required this.crossfade,
    required super.child,
  });

  final Object selectedId;
  final AnimationController controller;
  final _GlideRegistry registry;
  final Color color;
  final bool crossfade;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGlideLayer(
    selectedId: selectedId,
    controller: controller,
    registry: registry,
    color: color,
    crossfade: crossfade,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGlideLayer renderObject,
  ) {
    renderObject
      ..registry = registry
      ..color = color
      ..crossfade = crossfade
      ..selectedId = selectedId;
  }
}

class _RenderGlideLayer extends RenderProxyBox {
  _RenderGlideLayer({
    required Object selectedId,
    required this.controller,
    required this.registry,
    required Color color,
    required this.crossfade,
  }) : _selectedId = selectedId,
       _color = color;

  final AnimationController controller;
  _GlideRegistry registry;
  bool crossfade;

  Object _selectedId;
  Color _color;

  /// Where the pill was when the selection last changed.
  Rect? _from;

  /// True when the move crosses lines (or Reduce Motion): fade, don't glide.
  bool _fade = false;

  set color(Color v) {
    if (v == _color) return;
    _color = v;
    markNeedsPaint();
  }

  set selectedId(Object v) {
    if (v == _selectedId) return;
    final current = _currentRect();
    _selectedId = v;
    final target = _rectOf(v);
    _from = current;
    _fade =
        crossfade ||
        (current != null &&
            target != null &&
            (current.center.dy - target.center.dy).abs() > current.height / 2);
    controller.forward(from: 0);
    markNeedsPaint();
  }

  Rect? _rectOf(Object id) {
    final slot = registry.slots[id];
    if (slot == null || !slot.attached || !slot.hasSize) return null;
    return MatrixUtils.transformRect(
      slot.getTransformTo(this),
      Offset.zero & slot.size,
    );
  }

  /// The pill's rect right now (the dominant one while crossfading).
  Rect? _currentRect() {
    final to = _rectOf(_selectedId);
    final from = _from;
    final t = controller.value;
    if (to == null) return from;
    if (from == null || t >= 1) return to;
    if (_fade) return t < 0.5 ? from : to;
    return Rect.lerp(from, to, AuroraMotion.out.transform(t));
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    controller.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    controller.removeListener(markNeedsPaint);
    super.detach();
  }

  /// The pills drawn in the last paint (local rects), for tests.
  final List<Rect> drawn = <Rect>[];

  void _drawPill(Canvas canvas, Offset offset, Rect rect, double opacity) {
    if (opacity <= 0) return;
    drawn.add(rect);
    final paint = Paint()..color = _color.withValues(alpha: _color.a * opacity);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(offset),
        Radius.circular(rect.shortestSide / 2),
      ),
      paint,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    drawn.clear();
    final to = _rectOf(_selectedId);
    if (to != null) {
      final from = _from;
      final t = controller.value;
      if (from == null || t >= 1) {
        _drawPill(context.canvas, offset, to, 1);
      } else if (_fade) {
        _drawPill(context.canvas, offset, from, 1 - t);
        _drawPill(context.canvas, offset, to, t);
      } else {
        _drawPill(
          context.canvas,
          offset,
          Rect.lerp(from, to, AuroraMotion.out.transform(t))!,
          1,
        );
      }
    }
    super.paint(context, offset);
  }
}

/// The pill rects an [AuroraGlideGroup] drew in its last paint (one while
/// gliding, two while crossfading), for tests.
@visibleForTesting
List<Rect> debugGlidePills(RenderObject root) {
  final out = <Rect>[];
  void visit(RenderObject o) {
    if (o is _RenderGlideLayer) out.addAll(o.drawn);
    o.visitChildren(visit);
  }

  visit(root);
  return out;
}
