import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../settings/models/plan_usage.dart';
import '../../subscription_copy.dart';
import 'plan_usage_meter.dart';

/// The free plan's card: FREE pill, member-since, and a meter per cap.
class PlanUsageCard extends StatelessWidget {
  const PlanUsageCard({super.key, required this.usage, this.since});

  /// Name and usage of each capped thing, in the order drawn.
  final List<({String name, PlanUsage usage})> usage;

  /// `SINCE JUN 2026`; null hides it.
  final String? since;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.banner,
        border: Border.all(
          color: AuroraColors.inkBorderStrong,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space7),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const StatusChip(
                label: SubscriptionCopy.planFree,
                background: AuroraColors.paper,
                foreground: AuroraColors.inkBody,
                borderColor: AuroraColors.inkBorderStrong,
              ),
              if (since != null)
                Flexible(
                  child: Text(
                    since!,
                    textAlign: TextAlign.end,
                    style: AuroraType.meta,
                  ),
                ),
            ],
          ),
          Text(SubscriptionCopy.planUsing, style: AuroraSubType.cardTitle),
          for (final u in usage) PlanUsageMeter(name: u.name, usage: u.usage),
        ],
      ),
    );
  }
}
