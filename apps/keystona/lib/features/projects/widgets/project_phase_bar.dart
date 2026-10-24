import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../presenters/project_card_view.dart';

/// The segmented phase bar: done segments olive, the current one part-filled
/// in the schedule color, the rest outlined.
class ProjectPhaseBar extends StatelessWidget {
  const ProjectPhaseBar({
    super.key,
    required this.segments,
    required this.currentColor,
    required this.height,
    required this.gap,
  });

  final List<PhaseSegment> segments;
  final Color currentColor;

  /// Token sizes; scaled here.
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(gap)),
            Expanded(child: _Segment(segments[i], currentColor, a.of(height))),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment(this.segment, this.color, this.height);

  final PhaseSegment segment;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final done = segment.fill == SegmentFill.done;
    final current = segment.fill == SegmentFill.current;
    final ring = current ? color : AuroraColors.inkBorderStrong;
    return SizedBox(
      height: height,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.bar,
          border: done
              ? null
              : Border.all(color: ring, width: AuroraBorders.regular),
        ),
        child: ClipRRect(
          borderRadius: AuroraRadius.bar,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: done ? 1 : (current ? segment.fraction : 0),
              heightFactor: 1,
              child: ColoredBox(color: done ? AuroraColors.olive : color),
            ),
          ),
        ),
      ),
    );
  }
}
