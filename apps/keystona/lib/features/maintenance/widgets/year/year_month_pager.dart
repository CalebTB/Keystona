import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_tasks_a.dart';

/// The month list (C8): pages follow the finger 1:1 and snap; a tap on the
/// chart or a long jump slides from the side the month lies on.
///
/// This is not a `PageView`: pages are different heights and live inside the
/// screen's own scroll view, which a `PageView` cannot size to. Only the
/// current page (and the one sliding in) is built.
class YearMonthPager extends StatefulWidget {
  const YearMonthPager({
    super.key,
    required this.count,
    required this.selected,
    required this.onSelect,
    required this.pageBuilder,
  });

  final int count;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget Function(BuildContext context, int index) pageBuilder;

  @override
  State<YearMonthPager> createState() => _YearMonthPagerState();
}

class _YearMonthPagerState extends State<YearMonthPager>
    with SingleTickerProviderStateMixin {
  /// 0 to 1: how far the other page has slid in.
  late final AnimationController _slide;
  late int _base;
  int? _other;
  int _dir = 1;
  bool _dragging = false;
  double _dx = 0;

  @override
  void initState() {
    super.initState();
    _base = widget.selected;
    _slide = AnimationController(vsync: this)..addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  /// `animateTo` always reports `completed`, even when it settled back at 0,
  /// so what happened is read from the value.
  void _onStatus(AnimationStatus status) {
    final settled =
        status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed;
    if (_dragging || !mounted || !settled || _other == null) return;
    setState(() {
      if (_slide.value >= 1) _base = _other!;
      _other = null;
      _slide.value = 0;
    });
  }

  @override
  void didUpdateWidget(YearMonthPager old) {
    super.didUpdateWidget(old);
    final target = widget.selected;
    if (target == old.selected || target == _other) return;
    if (target == _base && _other == null) return;
    _slide.stop();
    if (_other != null) _base = _other!;
    if (target == _base) {
      _other = null;
      _slide.value = 0;
      return;
    }
    _other = target;
    _dir = target > _base ? 1 : -1;
    _slide.value = 0;
    _animateTo(1, AuroraMotionYear.monthSlide);
  }

  void _animateTo(double value, Duration full) {
    final duration = AuroraMotion.of(context).jump(full);
    _slide.animateTo(value, duration: duration, curve: AuroraMotion.out);
  }

  void _dragUpdate(DragUpdateDetails d, double width) {
    _dx += d.delta.dx;
    final dir = _dx < 0 ? 1 : -1;
    final neighbor = _base + dir;
    final exists = neighbor >= 0 && neighbor < widget.count;
    final share = (_dx.abs() / width).clamp(0.0, 1.0);
    setState(() {
      _dragging = true;
      _dir = dir;
      _other = exists ? neighbor : null;
      _slide.value = exists ? share : share * AuroraMotionYear.edgeResistance;
    });
  }

  void _dragEnd(DragEndDetails d) {
    final velocity = d.primaryVelocity ?? 0;
    final flung =
        velocity.abs() > AuroraTasksA.swipeVelocity &&
        (velocity < 0 ? 1 : -1) == _dir;
    final commit =
        _other != null &&
        (_slide.value > AuroraMotionYear.swipeCommit || flung);
    _dragging = false;
    _dx = 0;
    if (commit) {
      widget.onSelect(_other!);
      _animateTo(1, AuroraMotionYear.monthSlide * (1 - _slide.value));
    } else {
      _animateTo(0, AuroraMotionYear.monthSlide * _slide.value);
      if (_slide.value == 0) setState(() => _other = null);
    }
  }

  Widget _page(BuildContext context, int index, double x) =>
      Transform.translate(
        offset: Offset(x, 0),
        child: KeyedSubtree(
          key: ValueKey<int>(index),
          child: widget.pageBuilder(context, index),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) => _dragUpdate(d, width),
          onHorizontalDragEnd: _dragEnd,
          onHorizontalDragCancel: () => _dragEnd(DragEndDetails()),
          child: AnimatedBuilder(
            animation: _slide,
            builder: (context, _) {
              final p = _slide.value;
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  _page(context, _base, -_dir * p * width),
                  if (_other != null)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _page(context, _other!, _dir * (1 - p) * width),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
