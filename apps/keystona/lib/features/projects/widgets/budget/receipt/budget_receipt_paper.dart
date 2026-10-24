import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';

/// A strip of "paper" with a zigzag torn top edge and hairline sides, around
/// the itemized receipt.
class BudgetReceiptPaper extends StatelessWidget {
  const BudgetReceiptPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final zig = a.of(AuroraBudgetSizes.zigzagHeight);
    return CustomPaint(
      foregroundPainter: _PaperEdgePainter(
        zigHeight: zig,
        zigStep: a.of(AuroraBudgetSizes.zigzagStep),
        stroke: AuroraBorders.regular,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          a.of(AuroraSpacing.space8),
          zig + a.of(AuroraSpacing.space8),
          a.of(AuroraSpacing.space8),
          a.of(AuroraSpacing.space8),
        ),
        child: child,
      ),
    );
  }
}

class _PaperEdgePainter extends CustomPainter {
  const _PaperEdgePainter({
    required this.zigHeight,
    required this.zigStep,
    required this.stroke,
  });

  final double zigHeight;
  final double zigStep;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, size.height);
    path.lineTo(0, zigHeight);
    var x = 0.0;
    var up = false;
    while (x < size.width) {
      x = (x + zigStep / 2).clamp(0.0, size.width);
      path.lineTo(x, up ? zigHeight : 0);
      up = !up;
    }
    path.lineTo(size.width, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = AuroraColors.inkBorderStrong
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_PaperEdgePainter old) =>
      old.zigHeight != zigHeight || old.zigStep != zigStep;
}
