import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_steps_service.dart';
import 'setup_copy.dart';
import 'setup_progress_bar.dart';
import 'setup_step_row.dart';
import 'setup_step_state.dart';

/// Day one: "GET SET UP", the heading, the progress bar with its count, the
/// three step rows and a full-width cobalt button for the next step. When
/// every step is done it reads "Your home is set up." with "See my home".
class GetSetUpPanel extends StatelessWidget {
  const GetSetUpPanel({
    super.key,
    required this.steps,
    required this.onStep,
    required this.onSeeHome,
  });

  final List<SetupStep> steps;
  final ValueChanged<SetupStep> onStep;
  final VoidCallback onSeeHome;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final next = SetupStepsService.next(steps);
    final complete = SetupStepsService.isComplete(steps);
    final gap = SizedBox(height: a.of(AuroraSetupSizes.panelGap));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(SetupCopy.getSetUp, style: AuroraHomeTabType.eyebrow),
        SizedBox(height: a.of(AuroraSetupSizes.panelHeadGap)),
        Text(
          complete ? SetupCopy.allDoneTitle : SetupCopy.dayOneTitle,
          style: AuroraSetupType.heading,
        ),
        SizedBox(height: a.of(AuroraSetupSizes.panelHeadGap)),
        Text(
          complete ? SetupCopy.allDoneSub : SetupCopy.dayOneSub,
          style: AuroraSetupType.subCopy,
        ),
        gap,
        Row(
          children: [
            Expanded(child: SetupProgressBar(steps: steps)),
            SizedBox(width: a.of(AuroraSetupSizes.barCountGap)),
            Text(
              SetupCopy.doneCount(
                SetupStepsService.doneCount(steps),
                steps.length,
              ),
              style: AuroraSetupType.count,
            ),
          ],
        ),
        gap,
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < steps.length; i++)
                SetupStepRow(
                  step: steps[i],
                  number: i + 1,
                  state: SetupStepState.of(steps[i], next),
                  topDivider: i > 0,
                  onTap: () => onStep(steps[i]),
                ),
            ],
          ),
        ),
        SizedBox(height: a.of(AuroraSetupSizes.ctaGap)),
        if (next == null)
          _SeeHomeButton(onTap: onSeeHome)
        else
          PrimaryButton(
            label: SetupStepsService.ctaLabel(steps),
            onPressed: () => onStep(next),
            expand: true,
            large: true,
          ),
      ],
    );
  }
}

class _SeeHomeButton extends StatelessWidget {
  const _SeeHomeButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: SetupCopy.seeMyHome,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.buttonHeightLg),
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.olive,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: ExcludeSemantics(
          child: Text(SetupCopy.seeMyHome, style: AuroraType.button),
        ),
      ),
    );
  }
}
