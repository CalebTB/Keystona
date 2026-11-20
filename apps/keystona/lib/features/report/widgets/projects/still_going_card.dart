import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../models/report_project_choices.dart';
import '../../report_builder_copy.dart';

/// The dashed "still going" card: the project in progress and a switch that
/// lists it as "In progress" (off by default).
class StillGoingCard extends StatelessWidget {
  const StillGoingCard({
    super.key,
    required this.projects,
    required this.on,
    required this.onChanged,
  });

  final List<ReportStillGoing> projects;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final first = projects.first;
    final many = projects.length > 1;
    final title = many
        ? ReportBuilderCopy.stillGoingMany(projects.length)
        : first.name;
    final sub = many
        ? ReportBuilderCopy.phaseLine(null, 0)
        : ReportBuilderCopy.phaseLine(first.phase, first.phaseTotal);
    return CustomPaint(
      foregroundPainter: const _DashedBorder(),
      child: Padding(
        padding: a.all(AuroraSpacing.space6),
        child: Row(
          spacing: a.of(AuroraSpacing.space5),
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: a.of(AuroraSpacing.space1),
                children: [
                  Text(title, style: AuroraType.h2),
                  Text(sub, style: AuroraType.meta),
                ],
              ),
            ),
            AuroraSwitch(value: on, onChanged: onChanged, semanticLabel: title),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = AuroraRadius.xl.topLeft.x;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AuroraBorders.emphasis
      ..color = AuroraColors.inkBorderStrong;
    for (final PathMetric metric in path.computeMetrics()) {
      var at = 0.0;
      while (at < metric.length) {
        canvas.drawPath(
          metric.extractPath(at, at + AuroraReportBSizes.dashLength),
          paint,
        );
        at += AuroraReportBSizes.dashLength + AuroraReportBSizes.dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => false;
}
