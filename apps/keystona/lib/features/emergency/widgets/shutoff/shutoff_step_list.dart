import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../presenters/shutoff_steps.dart';
import '../../shutoff_copy.dart';

/// The numbered HOW steps: a ringed number and 17 pt text, with the bold runs
/// the step marks.
class ShutoffStepList extends StatelessWidget {
  const ShutoffStepList({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) SizedBox(height: a.of(AuroraSpacing.space7)),
          _Step(number: i + 1, text: steps[i]),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final style = AuroraEmergencyType.step;
    return Semantics(
      container: true,
      label: ShutoffCopy.stepLabel(number),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: a.of(AuroraEmergencySizes.stepCircle),
            height: a.of(AuroraEmergencySizes.stepCircle),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AuroraColors.ink,
                width: AuroraBorders.emphasis,
              ),
            ),
            child: Center(
              child: ExcludeSemantics(
                child: Text('$number', style: AuroraEmergencyType.stepNumber),
              ),
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space6)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: a.of(AuroraSpacing.space1)),
              child: Text.rich(
                TextSpan(
                  style: style,
                  children: [
                    for (final span in ShutoffSteps.spans(text))
                      TextSpan(
                        text: span.text,
                        style: span.bold
                            ? style.copyWith(fontWeight: FontWeight.w700)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
