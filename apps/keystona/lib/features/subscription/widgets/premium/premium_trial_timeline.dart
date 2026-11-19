import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../subscription_copy.dart';

/// How the free month works, honestly: today, the reminder, the first charge.
/// [chargeText] is the DAY 30 line built from the chosen plan's price.
class PremiumTrialTimeline extends StatelessWidget {
  const PremiumTrialTimeline({super.key, required this.chargeText});

  final String chargeText;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: SubscriptionCopy.timelineSemantics,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: a.of(AuroraSpacing.space2),
          children: [
            const _Step(
              fill: _BarFill.solid,
              label: SubscriptionCopy.timelineToday,
              body: SubscriptionCopy.timelineTodayBody,
            ),
            const _Step(
              fill: _BarFill.coralRing,
              label: SubscriptionCopy.timelineDay27,
              body: SubscriptionCopy.timelineDay27Body,
            ),
            _Step(
              fill: _BarFill.inkRing,
              label: SubscriptionCopy.timelineDay30,
              body: chargeText,
            ),
          ].map((s) => Expanded(child: s)).toList(),
        ),
      ),
    );
  }
}

enum _BarFill { solid, coralRing, inkRing }

class _Step extends StatelessWidget {
  const _Step({required this.fill, required this.label, required this.body});

  final _BarFill fill;
  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        Container(
          height: a.of(AuroraSubSizes.timelineBar),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.bar,
            color: fill == _BarFill.solid ? AuroraColors.coral : null,
            border: switch (fill) {
              _BarFill.solid => null,
              _BarFill.coralRing => Border.all(
                color: AuroraColors.coral,
                width: AuroraBorders.emphasis,
              ),
              _BarFill.inkRing => Border.all(
                color: AuroraColors.inkBorderStrong,
                width: AuroraBorders.regular,
              ),
            },
          ),
        ),
        Text(label, style: AuroraSubType.monoStrong),
        Text(body, style: AuroraSubType.timelineBody),
      ],
    );
  }
}
