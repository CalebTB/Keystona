import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../home_copy.dart';
import 'setup_copy.dart';

/// Day one: a dashed, empty Home Health card (ghost rings, a grey dash and
/// what to do to get a score). No coral until there is data.
class EmptyScoreCard extends StatelessWidget {
  const EmptyScoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final ring = a.of(AuroraSetupSizes.emptyRing);
    return Semantics(
      container: true,
      label: '${HomeCopy.heroEyebrow}. ${SetupCopy.emptyCaption}',
      child: ExcludeSemantics(
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(
            dash: a.of(AuroraSetupSizes.dashLength),
            gap: a.of(AuroraSetupSizes.dashGap),
          ),
          child: Padding(
            padding: EdgeInsets.all(a.of(AuroraSetupSizes.emptyCardPad)),
            child: Row(
              children: [
                CustomPaint(
                  size: Size.square(ring),
                  painter: const _GhostRingsPainter(),
                ),
                SizedBox(width: a.of(AuroraSetupSizes.emptyCardGap)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        HomeCopy.heroEyebrow,
                        style: AuroraHomeTabType.eyebrow,
                      ),
                      SizedBox(height: a.of(AuroraSetupSizes.emptyTextGap)),
                      Text('—', style: AuroraSetupType.emptyDash),
                      SizedBox(height: a.of(AuroraSetupSizes.emptyTextGap)),
                      Text(
                        SetupCopy.emptyCaption,
                        style: AuroraSetupType.emptyCaption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostRingsPainter extends CustomPainter {
  const _GhostRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = d * AuroraHomeTabSizes.ringStrokeFraction
      ..color = AuroraSetupColors.ghostRingTrack;
    for (final r in const [
      AuroraHomeTabSizes.ringOuterFraction,
      AuroraHomeTabSizes.ringMiddleFraction,
      AuroraHomeTabSizes.ringInnerFraction,
    ]) {
      canvas.drawCircle(center, d * r, paint);
    }
  }

  @override
  bool shouldRepaint(_GhostRingsPainter old) => false;
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.dash, required this.gap});

  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = AuroraRadius.xxl.topLeft;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(AuroraBorders.emphasis / 2),
      radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraBorders.emphasis
      ..color = AuroraColors.inkBorderStrong;
    final path = Path()..addRRect(rrect);
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = distance + dash;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.dash != dash || old.gap != gap;
}
