import 'package:flutter/material.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import '../../services/setup_steps_service.dart';
import 'setup_copy.dart';
import 'setup_progress_bar.dart';
import 'setup_step_row.dart';
import 'setup_step_state.dart';

/// Day one: "GET SET UP", the heading, the progress bar with its count, the
/// three step rows and a full-width cobalt button for the next step. When
/// every step is done it reads "Your home is set up." with "See my home".
class GetSetUpPanel extends StatefulWidget {
  const GetSetUpPanel({
    super.key,
    required this.steps,
    required this.onStep,
    required this.onSeeHome,
    this.play,
  });

  final List<SetupStep> steps;
  final ValueChanged<SetupStep> onStep;
  final VoidCallback onSeeHome;

  /// The motion in progress. A finishing play drops the last segment and
  /// raises "Your home is set up." with a success haptic.
  final SetupPlay? play;

  @override
  State<GetSetUpPanel> createState() => _GetSetUpPanelState();
}

class _GetSetUpPanelState extends State<GetSetUpPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise;
  late final Animation<double> _riseCurve;

  List<SetupStep> get steps => widget.steps;

  @override
  void initState() {
    super.initState();
    final total = AuroraMotionSetup.panelDelay + AuroraMotionSetup.panelRise;
    _rise = AnimationController(vsync: this, duration: total, value: 1);
    _rise.addListener(_onRise);
    _riseCurve = CurvedAnimation(
      parent: _rise,
      curve: Interval(
        AuroraMotionSetup.panelDelay.inMilliseconds / total.inMilliseconds,
        1,
        curve: AuroraMotionSetup.panelCurve,
      ),
    );
  }

  bool _started = false;
  bool _hapticDue = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(GetSetUpPanel old) {
    super.didUpdateWidget(old);
    if (!identical(old.play, widget.play)) _play();
  }

  void _play() {
    final play = widget.play;
    if (play == null || !play.finish) return;
    if (!AuroraMotion.of(context).animates()) return;
    _hapticDue = true;
    _rise.forward(from: 0);
  }

  /// The success haptic fires when the rise really starts running (a covered
  /// tab holds its tickers, so nothing is felt before Home is seen).
  void _onRise() {
    if (!_hapticDue || _rise.value <= 0) return;
    _hapticDue = false;
    AuroraHaptics.success(context);
  }

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  Widget _rising(Widget child) {
    return AnimatedBuilder(
      animation: _riseCurve,
      child: child,
      builder: (context, child) {
        final k = _riseCurve.value;
        return Opacity(
          opacity: k,
          child: Transform.translate(
            offset: Offset(
              0,
              context.aurora.of(AuroraMotionSetup.panelRiseFrom) * (1 - k),
            ),
            child: child,
          ),
        );
      },
    );
  }

  /// The heading and the final button change widget type when the last step
  /// completes; the bar and the step list are keyed so Column's child
  /// matching keeps their elements (and their motion state).
  Widget _heading(AuroraScale a, bool complete) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          complete ? SetupCopy.allDoneTitle : SetupCopy.dayOneTitle,
          style: AuroraSetupType.heading,
        ),
        SizedBox(height: a.of(AuroraSetupSizes.panelHeadGap)),
        Text(
          complete ? SetupCopy.allDoneSub : SetupCopy.dayOneSub,
          style: AuroraSetupType.subCopy,
        ),
      ],
    );
    return complete ? _rising(column) : column;
  }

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
        _heading(a, complete),
        gap,
        Row(
          key: const ValueKey('setup-bar'),
          children: [
            Expanded(
              child: SetupProgressBar(steps: steps, play: widget.play),
            ),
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
          key: const ValueKey('setup-steps'),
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
                  play: widget.play,
                  onTap: () => widget.onStep(steps[i]),
                ),
            ],
          ),
        ),
        SizedBox(height: a.of(AuroraSetupSizes.ctaGap)),
        if (next == null)
          _rising(_SeeHomeButton(onTap: widget.onSeeHome))
        else
          PrimaryButton(
            label: SetupStepsService.ctaLabel(steps),
            onPressed: () => widget.onStep(next),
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
