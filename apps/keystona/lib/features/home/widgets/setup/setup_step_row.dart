import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import 'setup_step_circle.dart';
import 'setup_step_state.dart';

/// One step of the checklist: circle, title, mono meta and a chevron. The
/// whole row is the tap target. [guide] is the checklist card look (numbered
/// circles, coloured meta); otherwise the plain day-one look.
class SetupStepRow extends StatelessWidget {
  const SetupStepRow({
    super.key,
    required this.step,
    required this.number,
    required this.state,
    required this.onTap,
    this.guide = false,
    this.topDivider = false,
    this.play,
  });

  final SetupStep step;

  /// 1-based position, drawn in the circle of the guide look.
  final int number;
  final SetupStepState state;
  final VoidCallback onTap;
  final bool guide;

  /// Hairline above the row (every row but the first).
  final bool topDivider;

  /// The motion in progress; only this row's own step plays it.
  final SetupPlay? play;

  Color get _metaColor {
    if (!guide) return AuroraColors.inkSecondary;
    return switch (state) {
      SetupStepState.done => AuroraColors.olive,
      SetupStepState.now => AuroraColors.coralDeep,
      SetupStepState.partial => AuroraColors.cobalt,
      SetupStepState.pending => AuroraColors.inkSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final done = state == SetupStepState.done;
    final titleStyle =
        (guide ? AuroraSetupType.stepTitleGuide : AuroraSetupType.stepTitleDay)
            .copyWith(
              color: done ? AuroraSetupColors.doneTitle : AuroraColors.ink,
              decoration: done ? TextDecoration.lineThrough : null,
            );
    final circle = SetupStepCircle(
      state: state,
      number: number,
      guide: guide,
      progress: step.progress,
      play: play != null && play!.fresh.contains(step.id) ? play : null,
    );
    return AuroraPressable(
      onTap: onTap,
      semanticLabel:
          '${step.title}, ${done ? 'done' : step.meta.toLowerCase()}',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.of(
            guide ? AuroraSetupSizes.rowMinGuide : AuroraSetupSizes.rowMinDay,
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSetupSizes.rowPadH),
          vertical: a.of(AuroraSetupSizes.rowPadV),
        ),
        decoration: BoxDecoration(
          border: topDivider
              ? const Border(
                  top: BorderSide(
                    color: AuroraColors.inkBorder,
                    width: AuroraBorders.hairline,
                  ),
                )
              : null,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              circle,
              SizedBox(
                width: a.of(
                  guide
                      ? AuroraSetupSizes.rowGapGuide
                      : AuroraSetupSizes.rowGapDay,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.title, style: titleStyle),
                    SizedBox(height: a.of(AuroraSetupSizes.rowTextGap)),
                    Text(
                      step.meta,
                      style: AuroraSetupType.stepMeta(
                        guide: guide,
                      ).copyWith(color: _metaColor),
                    ),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSetupSizes.rowChevronGap)),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraSetupSizes.rowChevron),
                color: AuroraColors.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
