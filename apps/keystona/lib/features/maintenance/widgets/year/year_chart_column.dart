import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/motion/motion_flags.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_tasks_a.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../tasks_copy.dart';

/// One month of the year chart: its task count, a bar as tall as the count
/// (relative to the busiest month) and the month's letter.
///
/// [entrance] drives the first rise (bar scales up with a slight spring, then
/// the count fades in) through this column's [index]; a later change of
/// [count] re-counts the bar after `index x recountStagger`.
class YearChartColumn extends StatefulWidget {
  const YearChartColumn({
    super.key,
    required this.month,
    required this.count,
    required this.fraction,
    required this.selected,
    required this.onTap,
    this.index = 0,
    this.entrance,
  });

  final DateTime month;
  final int count;

  /// [count] as a share of the busiest month, 0 to 1.
  final double fraction;
  final bool selected;
  final VoidCallback onTap;

  /// Position in the chart, for the staggers.
  final int index;

  /// The chart's single entrance controller; null draws the end state.
  final Animation<double>? entrance;

  /// Time for the whole entrance of a [columns]-column chart.
  static Duration entranceDuration(int columns) {
    final last = AuroraMotionYear.barStagger * (columns - 1);
    final bars =
        AuroraMotionYear.barRiseDelay + last + AuroraMotionYear.barRise;
    final counts =
        AuroraMotionYear.countDelay + last + AuroraMotionYear.countFade;
    return bars > counts ? bars : counts;
  }

  @override
  State<YearChartColumn> createState() => _YearChartColumnState();
}

class _YearChartColumnState extends State<YearChartColumn> {
  late int _count = widget.count;
  late double _fraction = widget.fraction;
  Timer? _recount;

  @override
  void didUpdateWidget(YearChartColumn old) {
    super.didUpdateWidget(old);
    if (widget.count == _count && widget.fraction == _fraction) return;
    _recount?.cancel();
    void settle() {
      if (!mounted) return;
      setState(() {
        _count = widget.count;
        _fraction = widget.fraction;
      });
    }

    if (!AuroraMotion.of(context).animates(MotionGroup.chart)) {
      settle();
      return;
    }
    _recount = Timer(AuroraMotionYear.recountStagger * widget.index, settle);
  }

  @override
  void dispose() {
    _recount?.cancel();
    super.dispose();
  }

  Interval _interval(Duration begin, Duration length, Curve curve) {
    final total = YearChartColumn.entranceDuration(
      AuroraTasksA.monthsShown,
    ).inMicroseconds;
    final start =
        (begin + AuroraMotionYear.barStagger * widget.index).inMicroseconds;
    return Interval(
      start / total,
      (start + length.inMicroseconds) / total,
      curve: curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final motion = AuroraMotion.of(context);
    final selected = widget.selected;
    final fill = motion.duration(
      AuroraMotionYear.selectFill,
      group: MotionGroup.chart,
    );
    final barHeight = a.of(
      (AuroraTasksA.barMaxHeight * _fraction).clamp(
        AuroraTasksA.barMinHeight,
        AuroraTasksA.barMaxHeight,
      ),
    );
    final rise = _interval(
      AuroraMotionYear.barRiseDelay,
      AuroraMotionYear.barRise,
      AuroraMotion.overshoot,
    );
    final fade = _interval(
      AuroraMotionYear.countDelay,
      AuroraMotionYear.countFade,
      AuroraMotion.out,
    );
    final entrance = widget.entrance ?? const AlwaysStoppedAnimation<double>(1);
    return AuroraPressable(
      onTap: widget.onTap,
      selected: selected,
      semanticLabel: TasksCopy.monthChartLabel(widget.month, widget.count),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: a.of(AuroraTasksA.monthColumn)),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: entrance,
                builder: (context, child) => Opacity(
                  opacity: fade.transform(entrance.value),
                  child: child,
                ),
                child: AnimatedDefaultTextStyle(
                  duration: fill,
                  style: AuroraTasksAType.chartCount(selected: selected),
                  child: Text('$_count'),
                ),
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              AnimatedBuilder(
                animation: entrance,
                builder: (context, child) => Transform.scale(
                  scaleY: rise.transform(entrance.value),
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
                child: AnimatedContainer(
                  duration: motion.jump(
                    AuroraMotionYear.recount,
                    group: MotionGroup.chart,
                  ),
                  curve: AuroraMotion.out,
                  width: a.of(AuroraTasksA.barWidth),
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: selected ? AuroraColors.ink : null,
                    borderRadius: BorderRadius.circular(
                      a.of(AuroraTasksA.barRadius),
                    ),
                    border: selected
                        ? null
                        : Border.all(
                            color: AuroraColors.inkCheckBorder,
                            width: AuroraBorders.emphasis,
                          ),
                  ),
                ),
              ),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              AnimatedDefaultTextStyle(
                duration: fill,
                style: AuroraTasksAType.chartLabel(selected: selected),
                child: Text(TasksCopy.monthLetter(widget.month)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
