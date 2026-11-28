import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import 'budget_chart_labels.dart';
import 'budget_chart_data.dart';
import 'budget_dash_path.dart';

/// Draws the budget chart: stepped spend line, dashed plan line, dotted
/// budget cap, TODAY line, dots, phase strip and month ticks.
///
/// [scale] is the Aurora scale factor (`context.aurora.of(1)`), applied to
/// every size token so the chart follows the screen like the rest of the UI.
class BudgetChartPainter extends CustomPainter {
  BudgetChartPainter({required this.data, required this.scale});

  final BudgetChartData data;
  final double scale;

  double _s(double token) => token * scale;

  /// Where the cap and TODAY labels were drawn last, for tests.
  @visibleForTesting
  Rect? capLabelRect;

  @visibleForTesting
  Rect? todayLabelRect;

  /// The trip amount labels, in dot order (dots without a tag are skipped).
  @visibleForTesting
  List<Rect> tagLabelRects = const [];

  /// The dots (with their ring) the labels keep clear of.
  @visibleForTesting
  List<Rect> dotRects = const [];

  TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final topInset = _s(AuroraBudgetSizes.chartTopInset);
    final stripHeight = data.phases.isEmpty
        ? 0.0
        : _s(AuroraBudgetSizes.phaseStripHeight);
    final labelRow = (data.monthTicks.isNotEmpty || data.startLabel != null)
        ? _s(AuroraBudgetSizes.chartBottomInset)
        : 0.0;
    final plotTop = topInset;
    final plotBottom = size.height - stripHeight - labelRow;
    if (plotBottom <= plotTop) return;

    double x(DateTime d) => data.fractionOf(d) * size.width;
    double y(double v) =>
        plotBottom - (v / data.yMax).clamp(0.0, 1.0) * (plotBottom - plotTop);

    final labels = _labelRects(size, plotTop, plotBottom, x, y);
    capLabelRect = labels.cap;
    todayLabelRect = labels.today;
    tagLabelRects = labels.tags;
    dotRects = labels.dots;
    _grid(canvas, size, y);
    _cap(canvas, size, plotTop, y, labels.cap);
    _plan(canvas, x, y);
    _spend(canvas, x, y);
    _dots(canvas, x, y, labels.tags);
    _today(canvas, x, plotTop, plotBottom, labels.today);
    _phases(canvas, x, plotBottom, stripHeight);
    _bottomLabels(canvas, size, x, plotBottom);
  }

  void _grid(Canvas canvas, Size size, double Function(double) y) {
    final line = Paint()
      ..color = AuroraColors.inkBorder
      ..strokeWidth = AuroraBudgetSizes.gridStroke;
    final style = AuroraType.labelSm.copyWith(color: AuroraColors.inkHelper);
    for (final v in data.gridValues) {
      final gy = y(v);
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), line);
      final tp = _text(BudgetChartData.gridLabel(v), style);
      tp.paint(
        canvas,
        Offset(0, gy - tp.height - _s(AuroraBudgetSizes.labelGap) / 2),
      );
    }
  }

  TextStyle get _capStyle => AuroraType.labelSm.copyWith(
    color: AuroraColors.ink,
    fontWeight: FontWeight.w700,
  );

  TextStyle get _todayStyle => AuroraType.labelSm.copyWith(
    color: AuroraColors.cobalt,
    fontWeight: FontWeight.w700,
  );

  double _capY(double plotTop, double Function(double) y) {
    final cap = data.cap;
    return data.capOffScale || cap == null ? plotTop : y(cap);
  }

  /// Every floating label, kept inside the chart and clear of each other and
  /// of the dots (see [BudgetChartLabels]). Trip amounts win their spot, then
  /// TODAY, then the cap.
  ({Rect? cap, Rect today, List<Rect> tags, List<Rect> dots}) _labelRects(
    Size size,
    double plotTop,
    double plotBottom,
    double Function(DateTime) x,
    double Function(double) y,
  ) {
    final gap = _s(AuroraBudgetSizes.labelGap);
    final obstacles = <Rect>[];
    final requests = <ChartLabelRequest>[];
    for (final d in data.dots) {
      final center = Offset(x(d.date), y(d.amount));
      final r = _s(d.radius) + _s(AuroraBudgetSizes.dotRing);
      obstacles.add(Rect.fromCircle(center: center, radius: r));
      final tag = d.tag;
      if (tag == null) continue;
      final tp = _text(tag, AuroraBudgetType.chartTag);
      requests.add((
        size: tp.size,
        topLeft: Offset(
          center.dx - tp.width / 2,
          center.dy - r - tp.height - gap,
        ),
      ));
    }
    final capTp = data.cap == null ? null : _text(data.capLabel, _capStyle);
    final todayTp = _text(BudgetCopy.today, _todayStyle);
    requests.add((
      size: todayTp.size,
      topLeft: Offset(
        x(data.today) - todayTp.width / 2,
        data.todayLabelAtBottom ? plotBottom + gap : 0.0,
      ),
    ));
    if (capTp != null) {
      requests.add((
        size: capTp.size,
        topLeft: Offset(
          size.width - capTp.width,
          _capY(plotTop, y) - capTp.height - gap,
        ),
      ));
    }
    final placed = BudgetChartLabels.place(
      bounds: Offset.zero & size,
      obstacles: obstacles,
      labels: requests,
      gap: gap,
    );
    final tagCount = requests.length - 1 - (capTp == null ? 0 : 1);
    return (
      cap: capTp == null ? null : placed.last,
      today: placed[tagCount],
      tags: placed.sublist(0, tagCount),
      dots: obstacles,
    );
  }

  void _cap(
    Canvas canvas,
    Size size,
    double plotTop,
    double Function(double) y,
    Rect? label,
  ) {
    final cap = data.cap;
    if (cap == null) return;
    final cy = _capY(plotTop, y);
    final paint = Paint()
      ..color = AuroraColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = _s(AuroraBudgetSizes.capStroke);
    drawDashedPath(
      canvas,
      Path()
        ..moveTo(0, cy)
        ..lineTo(size.width, cy),
      paint,
      dash: _s(AuroraBudgetSizes.capDash),
      gap: _s(AuroraBudgetSizes.capDashGap),
    );
    if (label != null) {
      _text(data.capLabel, _capStyle).paint(canvas, label.topLeft);
    }
  }

  void _plan(
    Canvas canvas,
    double Function(DateTime) x,
    double Function(double) y,
  ) {
    if (data.plan.length < 2) return;
    final path = Path()
      ..moveTo(x(data.plan.first.date), y(data.plan.first.amount));
    for (final p in data.plan.skip(1)) {
      path.lineTo(x(p.date), y(p.amount));
    }
    final paint = Paint()
      ..color = AuroraColors.cobalt
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = _s(AuroraBudgetSizes.planStroke);
    drawDashedPath(
      canvas,
      path,
      paint,
      dash: _s(AuroraBudgetSizes.planDash),
      gap: _s(AuroraBudgetSizes.planDashGap),
    );
  }

  void _spend(
    Canvas canvas,
    double Function(DateTime) x,
    double Function(double) y,
  ) {
    final path = Path()..moveTo(0, y(0));
    var last = 0.0;
    for (final p in data.spend) {
      path
        ..lineTo(x(p.date), y(last))
        ..lineTo(x(p.date), y(p.amount));
      last = p.amount;
    }
    path.lineTo(x(data.today), y(last));
    canvas.drawPath(
      path,
      Paint()
        ..color = data.spendColor
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = _s(AuroraBudgetSizes.spendStroke),
    );
  }

  void _dots(
    Canvas canvas,
    double Function(DateTime) x,
    double Function(double) y,
    List<Rect> tagRects,
  ) {
    var tagIndex = 0;
    for (final d in data.dots) {
      final center = Offset(x(d.date), y(d.amount));
      final r = _s(d.radius);
      final hollow = d.hollowStroke;
      canvas.drawCircle(center, r, Paint()..color = d.fill);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _s(
            hollow == null
                ? AuroraBudgetSizes.dotRing
                : AuroraBudgetSizes.dotRingItem,
          )
          ..color = hollow ?? AuroraColors.paper,
      );
      final tag = d.tag;
      if (tag != null) {
        _text(
          tag,
          AuroraBudgetType.chartTag,
        ).paint(canvas, tagRects[tagIndex++].topLeft);
      }
    }
  }

  void _today(
    Canvas canvas,
    double Function(DateTime) x,
    double plotTop,
    double plotBottom,
    Rect label,
  ) {
    final tx = x(data.today);
    canvas.drawLine(
      Offset(tx, plotTop),
      Offset(tx, plotBottom),
      Paint()
        ..color = AuroraColors.cobalt
        ..strokeWidth = _s(AuroraBudgetSizes.todayStroke),
    );
    _text(BudgetCopy.today, _todayStyle).paint(canvas, label.topLeft);
  }

  void _phases(
    Canvas canvas,
    double Function(DateTime) x,
    double plotBottom,
    double stripHeight,
  ) {
    if (data.phases.isEmpty) return;
    final top = plotBottom + _s(AuroraBudgetSizes.labelGap);
    final minWidth = _s(AuroraBudgetSizes.phaseCellMinWidth);
    final style = AuroraType.labelSm.copyWith(color: AuroraColors.inkSecondary);
    for (final p in data.phases) {
      final left = x(p.start);
      final width = (x(p.end) - left).clamp(minWidth, double.infinity);
      canvas.drawRect(
        Rect.fromLTWH(left, top, width, _s(AuroraBudgetSizes.phaseRule)),
        Paint()..color = p.rule,
      );
      final tp = TextPainter(
        text: TextSpan(text: p.name.toUpperCase(), style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: width);
      tp.paint(
        canvas,
        Offset(
          left,
          top +
              _s(AuroraBudgetSizes.phaseRule) +
              _s(AuroraBudgetSizes.labelGap) / 2,
        ),
      );
    }
  }

  void _bottomLabels(
    Canvas canvas,
    Size size,
    double Function(DateTime) x,
    double plotBottom,
  ) {
    final style = AuroraType.labelSm.copyWith(color: AuroraColors.inkHelper);
    final top = plotBottom + _s(AuroraBudgetSizes.labelGap);
    final start = data.startLabel;
    if (start != null) {
      _text(start, style).paint(canvas, Offset(0, top));
    }
    for (final m in data.monthTicks) {
      final tp = _text(BudgetFormat.monthUpper(m), style);
      tp.paint(canvas, Offset(x(m) - tp.width / 2, top));
    }
  }

  @override
  bool shouldRepaint(BudgetChartPainter old) =>
      old.data != data || old.scale != scale;
}
