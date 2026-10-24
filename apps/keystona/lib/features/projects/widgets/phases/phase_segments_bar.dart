import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// One segment of [PhaseSegmentsBar].
class PhaseSegment {
  const PhaseSegment(this.status, {this.fraction = 0});

  /// Phase status value.
  final String status;

  /// How much of an active segment is filled (0..1).
  final double fraction;
}

/// One thin segment per counted phase: olive when done, a cobalt-ringed bar
/// (partly filled) for the active one, a grey ring when still ahead.
class PhaseSegmentsBar extends StatelessWidget {
  const PhaseSegmentsBar({super.key, required this.segments});

  final List<PhaseSegment> segments;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSpacing.space1)),
            Expanded(child: _Segment(segments[i])),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment(this.segment);

  final PhaseSegment segment;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final done = segment.status == 'completed';
    final active = segment.status == 'in_progress' || segment.status == 'on_hold';
    return Container(
      height: a.of(AuroraPhaseSizes.barHeight),
      decoration: BoxDecoration(
        color: done ? AuroraColors.olive : null,
        borderRadius: AuroraRadius.bar,
        border: done
            ? null
            : Border.all(
                color: active ? AuroraColors.cobalt : AuroraColors.inkBorderStrong,
                width: AuroraBorders.regular,
              ),
      ),
      child: active
          ? ClipRRect(
              borderRadius: AuroraRadius.bar,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: segment.fraction.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: const ColoredBox(color: AuroraColors.cobalt),
                ),
              ),
            )
          : null,
    );
  }
}
