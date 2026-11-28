import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import '../../services/setup_steps_service.dart';
import 'setup_copy.dart';
import 'setup_step_circle.dart';
import 'setup_step_state.dart';

/// "FINISH SETTING UP" with a small "Hide" link and one row: how many steps
/// are left, the time they take and the next one. Tapping the row opens the
/// next step.
class SetupOneLiner extends StatelessWidget {
  const SetupOneLiner({
    super.key,
    required this.steps,
    required this.onNext,
    required this.onHide,
    this.play,
  });

  final List<SetupStep> steps;

  /// Called with the next unfinished step.
  final ValueChanged<SetupStep> onNext;
  final VoidCallback onHide;

  /// The motion in progress: the ring fills from the old fraction.
  final SetupPlay? play;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final next = SetupStepsService.next(steps);
    final doneFraction = steps.isEmpty
        ? 0.0
        : SetupStepsService.doneCount(steps) / steps.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                SetupCopy.finishSettingUp,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraHomeTabType.eyebrow,
              ),
            ),
            AuroraPressable(
              onTap: onHide,
              semanticLabel: SetupCopy.hideGuide,
              child: Container(
                constraints: BoxConstraints(
                  minWidth: a.of(AuroraSetupSizes.hideLinkMin),
                  minHeight: a.of(AuroraSetupSizes.hideLinkMin),
                ),
                alignment: Alignment.centerRight,
                child: ExcludeSemantics(
                  child: Text(SetupCopy.hide, style: AuroraSetupType.hideSmall),
                ),
              ),
            ),
          ],
        ),
        AuroraPressable(
          onTap: next == null ? null : () => onNext(next),
          semanticLabel:
              '${SetupStepsService.leftLine(steps)}. '
              '${next == null ? '' : SetupCopy.nextPrefix + next.nextLine}',
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: a.of(AuroraSetupSizes.oneLinerPadH),
              vertical: a.of(AuroraSetupSizes.oneLinerPadV),
            ),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.xl,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  SetupStepCircle(
                    state: SetupStepState.partial,
                    number: 0,
                    guide: true,
                    progress: doneFraction,
                    play: play,
                  ),
                  SizedBox(width: a.of(AuroraSetupSizes.rowGapGuide)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          SetupStepsService.leftLine(steps),
                          style: AuroraSetupType.stepTitleGuide,
                        ),
                        if (next != null) ...[
                          SizedBox(height: a.of(AuroraSetupSizes.rowTextGap)),
                          Text(
                            '${SetupCopy.nextPrefix}${next.nextLine}',
                            style: AuroraSetupType.stepMeta(guide: true),
                          ),
                        ],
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
        ),
      ],
    );
  }
}
