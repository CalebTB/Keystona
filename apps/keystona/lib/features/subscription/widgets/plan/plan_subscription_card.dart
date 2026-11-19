import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../services/plan_details.dart';
import '../../subscription_copy.dart';

/// The Premium card: pill and status, the price, and the billing rows.
class PlanSubscriptionCard extends StatelessWidget {
  const PlanSubscriptionCard({super.key, required this.details});

  final PlanDetails details;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: AuroraRadius.banner,
        border: Border.all(
          color: AuroraColors.cobalt,
          width: AuroraSubSizes.planCardRing,
        ),
      ),
      padding: a.all(AuroraSpacing.space7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space6),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: a.of(AuroraSpacing.space3),
            children: [
              const StatusChip.done(label: SubscriptionCopy.premiumPill),
              Flexible(
                child: Text(
                  details.statusLine,
                  textAlign: TextAlign.end,
                  style: AuroraType.meta,
                ),
              ),
            ],
          ),
          if (details.price != null)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: a.of(AuroraSpacing.space3),
              children: [
                Text(details.price!, style: AuroraSubType.bigPrice),
                Text(
                  details.perLabel,
                  style: AuroraType.button.copyWith(
                    color: AuroraColors.inkSecondary,
                  ),
                ),
              ],
            ),
          Column(
            children: [for (final row in details.rows) _DetailRow(row: row)],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.row});

  final PlanRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(vertical: AuroraSpacing.space5),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: a.of(AuroraSpacing.space5),
        children: [
          Flexible(child: Text(row.label, style: AuroraType.label)),
          Flexible(
            child: Text(
              row.value,
              textAlign: TextAlign.end,
              style: AuroraType.rowTitle,
            ),
          ),
        ],
      ),
    );
  }
}
