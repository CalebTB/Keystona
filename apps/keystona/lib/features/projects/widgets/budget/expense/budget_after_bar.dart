import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';

/// Before / after bar of a category: the money already spent in ink, the
/// change after it (tone color, or olive hatching for money back).
class BudgetAfterBar extends StatelessWidget {
  const BudgetAfterBar({
    super.key,
    required this.before,
    required this.after,
    required this.planned,
    required this.addColor,
    required this.hatched,
  });

  final double before;
  final double after;
  final double planned;
  final Color addColor;
  final bool hatched;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Container(
        height: a.of(AuroraBudgetSizes.afterBarHeight),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.hairline,
          ),
        ),
        child: ClipRRect(
          borderRadius: AuroraRadius.full,
          child: CustomPaint(
            painter: _AfterBarPainter(
              low: planned <= 0
                  ? 0
                  : (before < after ? before : after) / planned,
              high: planned <= 0
                  ? 0
                  : (before < after ? after : before) / planned,
              addColor: addColor,
              hatched: hatched,
              step: a.of(AuroraBudgetSizes.hatchStep),
              stroke: a.of(AuroraBudgetSizes.hatchStroke),
            ),
          ),
        ),
      ),
    );
  }
}

class _AfterBarPainter extends CustomPainter {
  const _AfterBarPainter({
    required this.low,
    required this.high,
    required this.addColor,
    required this.hatched,
    required this.step,
    required this.stroke,
  });

  final double low;
  final double high;
  final Color addColor;
  final bool hatched;
  final double step;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final lowX = low.clamp(0.0, 1.0) * size.width;
    final highX = high.clamp(0.0, 1.0) * size.width;
    canvas.drawRect(
      Rect.fromLTRB(0, 0, lowX, size.height),
      Paint()..color = AuroraColors.ink,
    );
    final rect = Rect.fromLTRB(lowX, 0, highX, size.height);
    if (!hatched) {
      canvas.drawRect(rect, Paint()..color = addColor);
      return;
    }
    canvas
      ..save()
      ..clipRect(rect);
    final paint = Paint()
      ..color = addColor
      ..strokeWidth = stroke;
    for (var x = rect.left - size.height; x < rect.right; x += step) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AfterBarPainter old) =>
      old.low != low ||
      old.high != high ||
      old.addColor != addColor ||
      old.hatched != hatched;
}
