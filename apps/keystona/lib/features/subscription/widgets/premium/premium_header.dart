import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/motion/arch/arch_painter.dart';
import '../../../../core/theme/aurora_arch.dart';
import '../../subscription_copy.dart';

/// Logo row, the headline and the one-line promise.
class PremiumHeader extends StatelessWidget {
  const PremiumHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: a.of(AuroraSpacing.space4),
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: a.of(AuroraSpacing.space3),
          runSpacing: a.of(AuroraSpacing.space1),
          children: [
            ArchMark(
              size: a.of(AuroraSubSizes.logo),
              tone: ArchTone.paper,
            ),
            Text('Keystona', style: AuroraSubType.wordmark),
            const StatusChip(
              label: SubscriptionCopy.premiumPill,
              background: AuroraColors.coral,
              foreground: AuroraColors.paper,
            ),
          ],
        ),
        Text(
          SubscriptionCopy.premiumHeadline,
          style: AuroraSubType.paywallHeadline,
        ),
        Text(SubscriptionCopy.premiumSub, style: AuroraSubType.body),
      ],
    );
  }
}
