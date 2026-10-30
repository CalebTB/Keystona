import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../models/home_snapshot.dart';
import 'setup_step_state.dart';

/// One segment per step: olive when done, an outline otherwise. The guide
/// look fills a partly done segment with cobalt; the day-one look outlines
/// the next step in cobalt.
class SetupProgressBar extends StatelessWidget {
  const SetupProgressBar({super.key, required this.steps, this.guide = false});

  final List<SetupStep> steps;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    SetupStep? next;
    for (final s in steps) {
      if (!s.done) {
        next = s;
        break;
      }
    }
    final height = a.of(
      guide ? AuroraSetupSizes.barHeightGuide : AuroraSetupSizes.barHeightDay,
    );
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSetupSizes.barGap)),
            Expanded(
              child: _Segment(
                height: height,
                state: SetupStepState.of(steps[i], next),
                progress: steps[i].progress,
                guide: guide,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.height,
    required this.state,
    required this.progress,
    required this.guide,
  });

  final double height;
  final SetupStepState state;
  final double progress;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    final done = state == SetupStepState.done;
    final highlight = !guide && state == SetupStepState.now;
    final fill = guide && state == SetupStepState.partial;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.bar,
        color: done ? AuroraColors.olive : null,
      ),
      foregroundDecoration: done
          ? null
          : BoxDecoration(
              borderRadius: AuroraRadius.bar,
              border: Border.all(
                color: highlight
                    ? AuroraColors.cobalt
                    : AuroraColors.inkBorderStrong,
                width: highlight
                    ? AuroraBorders.emphasis
                    : AuroraBorders.regular,
              ),
            ),
      child: fill
          ? Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: AuroraColors.cobalt),
                  child: SizedBox.expand(),
                ),
              ),
            )
          : null,
    );
  }
}
