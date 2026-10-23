import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../insurance_copy.dart';

/// "NOT COVERED" label and the dashed Flood card with its "Add a flood policy"
/// link. Shown while no flood policy exists.
class InsuranceNotCoveredCard extends StatelessWidget {
  const InsuranceNotCoveredCard({super.key, required this.onAddFlood});

  final VoidCallback onAddFlood;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(InsuranceCopy.notCovered, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        CustomPaint(
          foregroundPainter: _DashedBorder(
            radius: AuroraRadius.xl,
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.emphasis,
            dash: a.of(AuroraInsurance.dashLength),
            gap: a.of(AuroraInsurance.dashGap),
          ),
          child: Padding(
            padding: a.all(AuroraSpacing.space6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.waves,
                  size: a.of(AuroraInsurance.gapGlyph),
                  color: AuroraColors.inkSubtle,
                ),
                SizedBox(width: a.of(AuroraSpacing.space5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        InsuranceCopy.floodTitle,
                        style: AuroraType.bodyLg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(
                        InsuranceCopy.floodBody,
                        style: AuroraInsuranceType.gapBody,
                      ),
                      AuroraPressable(
                        onTap: onAddFlood,
                        enforceTouchTarget: true,
                        child: Text(
                          InsuranceCopy.floodAction,
                          style: AuroraType.buttonSm.copyWith(
                            color: AuroraColors.cobalt,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Dashed rounded-rectangle outline.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({
    required this.radius,
    required this.color,
    required this.width,
    required this.dash,
    required this.gap,
  });

  final BorderRadius radius;
  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final path = Path()
      ..addRRect(radius.toRRect(Offset.zero & size).deflate(width / 2));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color ||
      old.width != width ||
      old.dash != dash ||
      old.gap != gap ||
      old.radius != radius;
}
