import 'dart:math' as math;
import 'dart:ui';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import '../../models/project_phase.dart';
import '../../services/project_budget_service.dart';

/// A dot on the chart.
class ChartDot {
  const ChartDot({
    required this.date,
    required this.amount,
    required this.radius,
    required this.fill,
    this.hollowStroke,
    this.tag,
  });

  final DateTime date;

  /// Cumulative spend after this purchase (the dot's height).
  final double amount;

  /// Radius at the 390 pt reference width.
  final double radius;
  final Color fill;

  /// When set the dot is hollow (not paid yet) with this outline color.
  final Color? hollowStroke;

  /// Value tag drawn above the dot (big store trips).
  final String? tag;
}

/// A phase on the strip under the overview plot.
class ChartPhase {
  const ChartPhase({
    required this.name,
    required this.start,
    required this.end,
    required this.rule,
  });

  final String name;
  final DateTime start;
  final DateTime end;

  /// Top rule color: olive done, cobalt now, grey later.
  final Color rule;
}

/// Everything the budget chart draws, already mapped to chart terms. Pure
/// Dart: built from lines, phases and today, so it is tested without a
/// widget tree.
class BudgetChartData {
  const BudgetChartData({
    required this.start,
    required this.end,
    required this.today,
    required this.yMax,
    required this.spend,
    required this.plan,
    required this.cap,
    required this.capLabel,
    required this.capOffScale,
    required this.gridValues,
    required this.dots,
    required this.phases,
    required this.monthTicks,
    required this.spendColor,
    required this.todayLabelAtBottom,
    this.startLabel,
  });

  final DateTime start;
  final DateTime end;
  final DateTime today;
  final double yMax;

  /// Cumulative spend by purchase day (stepped line).
  final List<BudgetPoint> spend;

  /// Plan by phase (empty when no phase has dates and a budget).
  final List<BudgetPoint> plan;

  /// The budget cap (dotted line), or null.
  final double? cap;
  final String capLabel;

  /// The cap is far above the plot, so it is pinned to the top edge.
  final bool capOffScale;
  final List<double> gridValues;
  final List<ChartDot> dots;
  final List<ChartPhase> phases;
  final List<DateTime> monthTicks;
  final Color spendColor;
  final bool todayLabelAtBottom;
  final String? startLabel;

  /// Cap further than this many times the highest figure is pinned to the
  /// top instead of squashing the plot.
  static const double _capScaleLimit = 3;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The whole-project chart. [tripDots] draws one dot per store trip
  /// (big projects); otherwise one dot per line, with [selectedCategory]'s
  /// dots in coral.
  factory BudgetChartData.overview({
    required List<ProjectBudgetItem> items,
    required List<ProjectPhase> phases,
    required double total,
    required DateTime today,
    required String? selectedCategory,
    required bool tripDots,
    required String capText,
    required String capWayUpText,
  }) {
    final day = _day(today);
    final spend = ProjectBudgetService.spendCurve(items);
    final plan = ProjectBudgetService.planCurve(phases);
    final dates = <DateTime>[
      day,
      for (final p in spend) p.date,
      for (final p in plan) p.date,
    ]..sort();
    final start = dates.first;
    var end = dates.last;
    if (!end.isAfter(start)) end = start.add(AuroraBudgetSizes.minSpan);

    final maxSpend = spend.isEmpty ? 0.0 : spend.last.amount;
    final maxPlan = plan.isEmpty ? 0.0 : plan.last.amount;
    final dataMax = math.max(maxSpend, maxPlan);
    final capOff = total > 0 && dataMax > 0 && total > dataMax * _capScaleLimit;
    final top = capOff ? dataMax : math.max(total, dataMax);
    final yMax = (top <= 0 ? 1.0 : top) * AuroraBudgetSizes.yHeadroom;

    final dots = tripDots
        ? _tripDots(items)
        : _lineDots(items, selectedCategory);
    final strip = _phaseStrip(phases, day);
    return BudgetChartData(
      start: start,
      end: end,
      today: day,
      yMax: yMax,
      spend: spend,
      plan: plan,
      cap: total > 0 ? total : null,
      capLabel: capOff ? capWayUpText : capText,
      capOffScale: capOff,
      gridValues: _grid(capOff ? dataMax : yMax, total),
      dots: dots,
      phases: tripDots ? const [] : strip,
      monthTicks: tripDots ? _months(start, end) : const [],
      spendColor: AuroraColors.ink,
      todayLabelAtBottom: false,
    );
  }

  /// One category against its own budget.
  factory BudgetChartData.category({
    required List<ProjectBudgetItem> items,
    required double planned,
    required DateTime today,
    required bool over,
    required String capText,
  }) {
    final day = _day(today);
    final sorted = [...items]..sort((a, b) => a.date.compareTo(b.date));
    final first = sorted.isEmpty ? day : _day(sorted.first.date);
    final last = sorted.isEmpty ? day : _day(sorted.last.date);
    final start = first.subtract(AuroraBudgetSizes.categoryLead);
    final lateEdge = last.isAfter(day) ? last : day;
    final end = lateEdge.add(AuroraBudgetSizes.categoryTail);
    final spend = ProjectBudgetService.spendCurve(items);
    final maxSpend = spend.isEmpty ? 0.0 : spend.last.amount;
    final top = math.max(planned, maxSpend);
    final dots = <ChartDot>[];
    var running = 0;
    final byTime = [...items]
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
      });
    for (final item in byTime) {
      running += ProjectBudgetService.toCents(item.amount);
      dots.add(
        ChartDot(
          date: _day(item.date),
          amount: ProjectBudgetService.fromCents(running),
          radius: AuroraBudgetSizes.dotItem,
          fill: item.isPaid ? AuroraColors.ink : AuroraColors.paper,
          hollowStroke: item.isPaid ? null : AuroraColors.amber,
        ),
      );
    }
    return BudgetChartData(
      start: start,
      end: end,
      today: day,
      yMax: (top <= 0 ? 1.0 : top) * AuroraBudgetSizes.yHeadroom,
      spend: spend,
      plan: const [],
      cap: planned > 0 ? planned : null,
      capLabel: capText,
      capOffScale: false,
      gridValues: const [],
      dots: dots,
      phases: const [],
      monthTicks: const [],
      spendColor: over ? AuroraColors.coral : AuroraColors.ink,
      todayLabelAtBottom: true,
      startLabel: BudgetFormat.dayUpper(start),
    );
  }

  static List<ChartDot> _lineDots(
    List<ProjectBudgetItem> items,
    String? selected,
  ) {
    final sorted = [...items]
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
      });
    var running = 0;
    final dots = <ChartDot>[];
    for (final item in sorted) {
      running += ProjectBudgetService.toCents(item.amount);
      final isSelected = selected != null && item.category == selected;
      dots.add(
        ChartDot(
          date: _day(item.date),
          amount: ProjectBudgetService.fromCents(running),
          radius: isSelected
              ? AuroraBudgetSizes.dotSelected
              : AuroraBudgetSizes.dotSmall,
          fill: isSelected ? AuroraColors.coral : AuroraColors.ink,
        ),
      );
    }
    return dots;
  }

  static List<ChartDot> _tripDots(List<ProjectBudgetItem> items) {
    final groups = ProjectBudgetService.groupByTrip(items, const [])
      ..sort((a, b) => a.date.compareTo(b.date));
    var running = 0;
    final dots = <ChartDot>[];
    for (final g in groups) {
      running += ProjectBudgetService.toCents(g.total);
      final big = g.lines.length > 1;
      final radius = big
          ? math.max(
              AuroraBudgetSizes.dotTripMin,
              math.sqrt(g.total.abs()) / AuroraBudgetSizes.dotTripDivisor,
            )
          : AuroraBudgetSizes.dotSmall;
      dots.add(
        ChartDot(
          date: g.date,
          amount: ProjectBudgetService.fromCents(running),
          radius: radius,
          fill: big ? AuroraColors.coral : AuroraColors.ink,
          tag: big && g.total > AuroraBudgetSizes.tripTagMinAmount
              ? BudgetFormat.money(g.total)
              : null,
        ),
      );
    }
    return dots;
  }

  static List<ChartPhase> _phaseStrip(List<ProjectPhase> phases, DateTime day) {
    final out = <ChartPhase>[];
    for (final p in phases) {
      final s = p.plannedStartDate;
      final e = p.plannedEndDate;
      if (p.status == 'cancelled' || s == null || e == null) continue;
      final start = _day(s);
      final end = _day(e);
      final done = p.status == 'completed' || end.isBefore(day);
      final now = !done && !start.isAfter(day);
      out.add(
        ChartPhase(
          name: p.name,
          start: start,
          end: end.isBefore(start) ? start : end,
          rule: done
              ? AuroraColors.olive
              : now
              ? AuroraColors.cobalt
              : AuroraColors.inkTrackOff,
        ),
      );
    }
    return out;
  }

  static List<DateTime> _months(DateTime start, DateTime end) {
    final ticks = <DateTime>[];
    var m = DateTime(start.year, start.month + 1);
    while (m.isBefore(end)) {
      ticks.add(m);
      m = DateTime(m.year, m.month + 1);
    }
    return ticks;
  }

  /// Round-number grid values under [top] (at most [AuroraBudgetSizes
  /// .gridMaxLines]), never at the cap itself.
  static List<double> _grid(double top, double cap) {
    if (top <= 0) return const [];
    final raw = top / (AuroraBudgetSizes.gridMaxLines + 1);
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor());
    var step = magnitude.toDouble();
    for (final m in AuroraBudgetSizes.gridSteps) {
      step = m * magnitude;
      if (step >= raw) break;
    }
    final values = <double>[];
    for (var v = step; v < top; v += step) {
      if (cap > 0 && (v - cap).abs() < step * AuroraBudgetSizes.capClearance) {
        continue;
      }
      values.add(v);
    }
    return values;
  }

  /// `$5K` / `$500`: a grid label.
  static String gridLabel(double v) {
    if (v >= AuroraBudgetSizes.thousand) {
      final k = v / AuroraBudgetSizes.thousand;
      return '\$${k == k.roundToDouble() ? k.round() : k.toStringAsFixed(1)}K';
    }
    return '\$${v.round()}';
  }

  /// Where [d] falls between [start] and [end], 0-1.
  double fractionOf(DateTime d) {
    final total = end.difference(start).inHours;
    if (total <= 0) return 0;
    return (d.difference(start).inHours / total).clamp(0.0, 1.0);
  }
}
