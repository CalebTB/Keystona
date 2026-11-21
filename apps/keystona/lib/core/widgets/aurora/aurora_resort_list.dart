import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';

/// C9: a non-scrolling column that re-sorts when a filter changes instead of
/// re-rendering (board MmFilter).
///
/// Pass every item and say which ones show with [isVisible]. When the answer
/// changes, the final layout is computed first and the motion moves into it:
/// rows that still match slide to their new slots (400 ms `out`, 30 ms apart
/// in list order, the stagger capped at the first 8); rows that no longer
/// match fade out in 150 ms and shrink to 96%; going back, the hidden rows
/// fade and scale back in over 300 ms starting 100 ms after the slides do.
/// The column's height follows the slides, so what is below it never jumps.
///
/// Items keep their state by [keyOf]. Hidden rows take no space, no taps and
/// no screen-reader focus. Reduce Motion: rows go to their slots at once and
/// the fades become one 150 ms crossfade.
class AuroraResortList<T> extends StatefulWidget {
  const AuroraResortList({
    super.key,
    required this.items,
    required this.keyOf,
    required this.builder,
    this.isVisible,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item) builder;

  /// Whether [item] shows. Null shows every item.
  final bool Function(T item)? isVisible;

  @override
  State<AuroraResortList<T>> createState() => _AuroraResortListState<T>();
}

class _AuroraResortListState<T> extends State<AuroraResortList<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionControls.resortTotal,
    value: 1,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = !AuroraMotion.of(context).animates();
    _controller.duration = reduce
        ? AuroraMotion.fade
        : AuroraMotionControls.resortTotal;
    final visible = <Object>{};
    final children = <Widget>[];
    for (final item in widget.items) {
      final id = widget.keyOf(item);
      if (widget.isVisible?.call(item) ?? true) visible.add(id);
      children.add(
        _ResortSlot(
          key: ValueKey<Object>(id),
          id: id,
          child: widget.builder(context, item),
        ),
      );
    }
    return _ResortColumn(
      controller: _controller,
      visible: visible,
      reduceMotion: reduce,
      children: children,
    );
  }
}

class _ResortParentData extends ContainerBoxParentData<RenderBox> {
  Object? id;
  double height = 0;

  /// Target slot (final layout) and where the row started the move.
  double toY = 0;
  double fromY = 0;
  double fromOpacity = 1;
  double fromScale = 1;

  /// Position among the rows that show, for the stagger.
  int rank = 0;

  bool initialized = false;

  /// Was hidden and now shows: starts in its slot, no slide.
  bool snap = false;
}

class _ResortSlot extends ParentDataWidget<_ResortParentData> {
  const _ResortSlot({super.key, required this.id, required super.child});

  final Object id;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _ResortParentData;
    if (data.id != id) {
      data.id = id;
      renderObject.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _ResortColumn;
}

class _ResortColumn extends MultiChildRenderObjectWidget {
  const _ResortColumn({
    required this.controller,
    required this.visible,
    required this.reduceMotion,
    required super.children,
  });

  final AnimationController controller;
  final Set<Object> visible;
  final bool reduceMotion;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderResortColumn(
    controller: controller,
    visible: visible,
    reduceMotion: reduceMotion,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderResortColumn renderObject,
  ) {
    renderObject
      ..reduceMotion = reduceMotion
      ..visible = visible;
  }
}

/// The timeline of one row, a pure function of time so it can be tested.
@visibleForTesting
class ResortTimeline {
  const ResortTimeline._();

  /// Stagger delay (ms) of the row at [rank] among the rows that show.
  static double delayMs(int rank) =>
      AuroraMotionControls.resortStagger.inMilliseconds *
      math.min(rank, AuroraMotionControls.resortStaggerCap - 1).toDouble();

  static double _span(double ms, double start, double length) =>
      ((ms - start) / length).clamp(0.0, 1.0);

  /// Slide progress (eased) of a row that shows.
  static double slide(double ms, int rank, {required bool reduce}) {
    if (reduce) return 1;
    return AuroraMotion.out.transform(
      _span(
        ms,
        delayMs(rank),
        AuroraMotionControls.resortSlide.inMilliseconds.toDouble(),
      ),
    );
  }

  /// Fade-out progress (eased) of a row that no longer matches.
  static double fadeOut(double ms) => AuroraMotion.out.transform(
    _span(ms, 0, AuroraMotionControls.resortFadeOut.inMilliseconds.toDouble()),
  );

  /// Fade-in progress (eased) of a row that matches again.
  static double fadeIn(double ms, {required bool reduce}) {
    if (reduce) {
      return _span(ms, 0, AuroraMotion.fade.inMilliseconds.toDouble());
    }
    return AuroraMotion.out.transform(
      _span(
        ms,
        AuroraMotionControls.resortFadeInDelay.inMilliseconds.toDouble(),
        AuroraMotionControls.resortFadeIn.inMilliseconds.toDouble(),
      ),
    );
  }
}

@visibleForTesting
class RenderResortColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ResortParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ResortParentData> {
  RenderResortColumn({
    required this.controller,
    required Set<Object> visible,
    required this.reduceMotion,
  }) : _visible = visible;

  final AnimationController controller;
  bool reduceMotion;
  Set<Object> _visible;

  double _fromHeight = 0;
  double _toHeight = 0;
  bool _sized = false;

  set visible(Set<Object> next) {
    if (setEquals(next, _visible)) return;
    final ms = _ms;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ResortParentData;
      if (!data.initialized) continue;
      final s = _stateOf(data, ms);
      data.fromY = s.y;
      data.fromOpacity = s.opacity;
      data.fromScale = s.scale;
      data.snap = !_visible.contains(data.id) && next.contains(data.id);
    }
    _fromHeight = _heightAt(ms);
    _visible = next;
    controller.forward(from: 0);
    markNeedsLayout();
  }

  double get _ms =>
      controller.value *
      (controller.duration ?? AuroraMotionControls.resortTotal).inMilliseconds
          .toDouble();

  double _heightAt(double ms) {
    if (reduceMotion) return _toHeight;
    final t = AuroraMotion.out.transform(
      (ms / AuroraMotionControls.resortSlide.inMilliseconds).clamp(0.0, 1.0),
    );
    return _fromHeight + (_toHeight - _fromHeight) * t;
  }

  ({double y, double opacity, double scale}) _stateOf(
    _ResortParentData data,
    double ms,
  ) {
    const hiddenScale = AuroraMotionControls.resortHiddenScale;
    if (_visible.contains(data.id)) {
      final slide = ResortTimeline.slide(ms, data.rank, reduce: reduceMotion);
      final y = data.fromY + (data.toY - data.fromY) * slide;
      final fade = ResortTimeline.fadeIn(ms, reduce: reduceMotion);
      return (
        y: y,
        opacity: data.fromOpacity + (1 - data.fromOpacity) * fade,
        scale: data.fromScale + (1 - data.fromScale) * fade,
      );
    }
    final fade = ResortTimeline.fadeOut(ms);
    return (
      y: data.fromY,
      opacity: data.fromOpacity * (1 - fade),
      scale: data.fromScale + (hiddenScale - data.fromScale) * fade,
    );
  }

  /// Where row [id] is painted right now (y, opacity, scale), for tests.
  ({double y, double opacity, double scale})? debugRowState(Object id) {
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ResortParentData;
      if (data.id == id) return _stateOf(data, _ms);
    }
    return null;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ResortParentData) {
      child.parentData = _ResortParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    controller.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    controller.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _maxOf((c) => c.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _maxOf((c) => c.getMaxIntrinsicWidth(height));

  double _maxOf(double Function(RenderBox) f) {
    var v = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      v = math.max(v, f(c));
    }
    return v;
  }

  double _sumVisible(double Function(RenderBox) f) {
    var v = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ResortParentData;
      if (_visible.contains(data.id)) v += f(c);
    }
    return v;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sumVisible((c) => c.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _sumVisible((c) => c.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _sumVisible(
        (c) => c
            .getDryLayout(BoxConstraints.tightFor(width: constraints.maxWidth))
            .height,
      ),
    ),
  );

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final childConstraints = BoxConstraints(minWidth: width, maxWidth: width);
    var y = 0.0;
    var rank = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ResortParentData;
      c.layout(childConstraints, parentUsesSize: true);
      data.height = c.size.height;
      final shows = _visible.contains(data.id);
      if (shows) {
        data.toY = y;
        data.rank = rank++;
        y += data.height;
      } else if (!data.initialized) {
        data.toY = y;
      }
      if (!data.initialized) {
        data.initialized = true;
        data.fromY = data.toY;
        data.fromOpacity = shows ? 1 : 0;
        data.fromScale = shows ? 1 : AuroraMotionControls.resortHiddenScale;
      }
      if (data.snap) {
        data.fromY = data.toY;
        data.snap = false;
      }
    }
    _toHeight = y;
    if (!_sized) {
      _sized = true;
      _fromHeight = y;
    }
    size = constraints.constrain(Size(width, _heightAt(_ms)));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final ms = _ms;
    final animating = controller.isAnimating || controller.value < 1;
    void paintChildren(PaintingContext ctx, Offset origin) {
      for (var c = firstChild; c != null; c = childAfter(c)) {
        final data = c.parentData! as _ResortParentData;
        final s = _stateOf(data, ms);
        if (s.opacity <= 0) continue;
        final at = origin + Offset(0, s.y);
        if (s.opacity >= 1 && s.scale == 1) {
          ctx.paintChild(c, at);
          continue;
        }
        final box = c;
        final centre = Offset(box.size.width / 2, box.size.height / 2);
        ctx.pushOpacity(at, (s.opacity * 255).round().clamp(0, 255), (o, p) {
          o.pushTransform(
            needsCompositing,
            p,
            Matrix4.translationValues(centre.dx, centre.dy, 0)
              ..scaleByDouble(s.scale, s.scale, 1, 1)
              ..translateByDouble(-centre.dx, -centre.dy, 0, 1),
            (o2, p2) => o2.paintChild(box, p2),
          );
        });
      }
    }

    if (animating) {
      context.pushClipRect(
        needsCompositing,
        offset,
        Offset.zero & size,
        paintChildren,
      );
    } else {
      paintChildren(context, offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final ms = _ms;
    for (var c = lastChild; c != null; c = childBefore(c)) {
      final data = c.parentData! as _ResortParentData;
      if (!_visible.contains(data.id)) continue;
      final s = _stateOf(data, ms);
      final box = c;
      final hit = result.addWithPaintOffset(
        offset: Offset(0, s.y),
        position: position,
        hitTest: (result, transformed) =>
            box.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final data = child.parentData! as _ResortParentData;
    transform.translateByDouble(0, _stateOf(data, _ms).y, 0, 1);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final data = c.parentData! as _ResortParentData;
      if (_visible.contains(data.id)) visitor(c);
    }
  }
}
