import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import '../../services/setup_steps_service.dart';
import 'setup_copy.dart';
import 'setup_progress_bar.dart';
import 'setup_pulse_dot.dart';
import 'setup_step_row.dart';
import 'setup_step_state.dart';

/// "SET UP YOUR HOME": the coral-outline checklist card (done count, minutes
/// left, segmented bar, helper, step rows) with the "Hide the setup guide"
/// link below it.
class SetupChecklistCard extends StatelessWidget {
  const SetupChecklistCard({
    super.key,
    required this.steps,
    required this.onStep,
    required this.onHide,
    this.play,
  });

  final List<SetupStep> steps;
  final ValueChanged<SetupStep> onStep;
  final VoidCallback onHide;
  final SetupPlay? play;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final next = SetupStepsService.next(steps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Eyebrow(),
        SizedBox(height: a.of(AuroraSetupSizes.eyebrowGap)),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.banner,
            border: Border.all(
              color: AuroraColors.coral,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  a.of(AuroraSetupSizes.cardHeadPadH),
                  a.of(AuroraSetupSizes.cardHeadPadTop),
                  a.of(AuroraSetupSizes.cardHeadPadH),
                  a.of(AuroraSetupSizes.cardHeadPadBottom),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(steps: steps),
                    SizedBox(height: a.of(AuroraSetupSizes.cardHeadGap)),
                    SetupProgressBar(steps: steps, guide: true, play: play),
                    SizedBox(height: a.of(AuroraSetupSizes.cardHeadGap)),
                    Text(SetupCopy.guideHelper, style: AuroraSetupType.helper),
                  ],
                ),
              ),
              for (var i = 0; i < steps.length; i++)
                SetupStepRow(
                  step: steps[i],
                  number: i + 1,
                  state: SetupStepState.of(steps[i], next),
                  guide: true,
                  topDivider: true,
                  play: play,
                  onTap: () => onStep(steps[i]),
                ),
            ],
          ),
        ),
        SizedBox(height: a.of(AuroraSetupSizes.hideGap)),
        Center(
          child: AuroraPressable(
            onTap: onHide,
            semanticLabel: SetupCopy.hideGuide,
            child: Container(
              constraints: BoxConstraints(
                minHeight: a.of(AuroraSetupSizes.hideLinkMin),
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: Text(
                  SetupCopy.hideGuide,
                  style: AuroraSetupType.hideLink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        const SetupPulseDot(),
        SizedBox(width: a.of(AuroraSetupSizes.eyebrowDotGap)),
        Flexible(
          child: Text(
            SetupCopy.setUpYourHome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuroraSetupType.pulseEyebrow,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.steps});

  final List<SetupStep> steps;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            SetupStepsService.doneLabel(steps),
            style: AuroraSetupType.doneHeader,
          ),
        ),
        SizedBox(width: a.of(AuroraSetupSizes.eyebrowGap)),
        Flexible(
          child: Text(
            SetupStepsService.minutesLeftLabel(steps),
            textAlign: TextAlign.end,
            style: AuroraSetupType.count,
          ),
        ),
      ],
    );
  }
}
