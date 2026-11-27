import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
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

    _grid(canvas, size, y);
    _cap(canvas, size, plotTop, y);
    _plan(canvas, x, y);
    _spend(canvas, x, y);
    _dots(canvas, x, y);
    _today(canvas, x, plotTop, plotBottom, size);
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

  void _cap(
    Canvas canvas,
    Size size,
    double plotTop,
    double Function(double) y,
  ) {
    final cap = data.cap;
    if (cap == null) return;
    final cy = data.capOffScale ? plotTop : y(cap);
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
    final tp = _text(
      data.capLabel,
      AuroraType.labelSm.copyWith(
        color: AuroraColors.ink,
        fontWeight: FontWeight.w700,
      ),
    );
    tp.paint(
      canvas,
      Offset(
        size.width - tp.width,
        cy - tp.height - _s(AuroraBudgetSizes.labelGap),
      ),
    );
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
  ) {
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
        final tp = _text(tag, AuroraBudgetType.chartTag);
        tp.paint(
          canvas,
          Offset(
            center.dx - tp.width / 2,
            center.dy - r - tp.height - _s(AuroraBudgetSizes.labelGap),
          ),
        );
      }
    }
  }

  void _today(
    Canvas canvas,
    double Function(DateTime) x,
    double plotTop,
    double plotBottom,
    Size size,
  ) {
    final tx = x(data.today);
    canvas.drawLine(
      Offset(tx, plotTop),
      Offset(tx, plotBottom),
      Paint()
        ..color = AuroraColors.cobalt
        ..strokeWidth = _s(AuroraBudgetSizes.todayStroke),
    );
    final tp = _text(
      BudgetCopy.today,
      AuroraType.labelSm.copyWith(
        color: AuroraColors.cobalt,
        fontWeight: FontWeight.w700,
      ),
    );
    final dx = (tx - tp.width / 2).clamp(0.0, size.width - tp.width);
    final dy = data.todayLabelAtBottom
        ? plotBottom + _s(AuroraBudgetSizes.labelGap)
        : 0.0;
    tp.paint(canvas, Offset(dx, dy));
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
