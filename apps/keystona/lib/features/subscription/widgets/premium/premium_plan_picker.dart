import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/subscription_state.dart';
import '../../services/paywall_text.dart';
import '../../services/price_math.dart';
import '../../subscription_copy.dart';

/// Yearly and Monthly as radio cards. Prices are the store's own strings.
class PremiumPlanPicker extends StatelessWidget {
  const PremiumPlanPicker({
    super.key,
    required this.offer,
    required this.selected,
    required this.onChanged,
  });

  final PaywallOffer offer;
  final PlanChoice selected;
  final ValueChanged<PlanChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final save = PaywallText.savePercent(offer);
    return Semantics(
      container: true,
      label: SubscriptionCopy.planPickerSemantics,
      child: Column(
        spacing: a.of(AuroraSpacing.space4),
        children: [
          _PlanOption(
            name: SubscriptionCopy.planYearly,
            note: SubscriptionCopy.perMonthBilledOnce(
              PriceMath.perMonthLabel(offer),
            ),
            price: offer.yearlyPriceString,
            saveLabel: save == 0 ? null : SubscriptionCopy.savePill(save),
            selected: selected == PlanChoice.yearly,
            onTap: () => onChanged(PlanChoice.yearly),
          ),
          _PlanOption(
            name: SubscriptionCopy.planMonthly,
            note: SubscriptionCopy.monthlyNote,
            price: offer.monthlyPriceString,
            selected: selected == PlanChoice.monthly,
            onTap: () => onChanged(PlanChoice.monthly),
          ),
        ],
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.name,
    required this.note,
    required this.price,
    required this.selected,
    required this.onTap,
    this.saveLabel,
  });

  final String name;
  final String note;
  final String price;
  final String? saveLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$name, $price',
      excludeSemantics: true,
      onTap: onTap,
      child: AuroraPressable(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSubSizes.planCardMin),
          ),
          padding: a.symmetric(
            horizontal: AuroraSpacing.space7,
            vertical: AuroraSpacing.space5,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: selected ? AuroraColors.ink : AuroraColors.inkBorderStrong,
              width: selected
                  ? AuroraSubSizes.planRing
                  : AuroraSubSizes.planRingIdle,
            ),
          ),
          child: Row(
            spacing: a.of(AuroraSpacing.space5),
            children: [
              _Radio(selected: selected),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: a.of(AuroraSpacing.space1),
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: a.of(AuroraSpacing.space3),
                      runSpacing: a.of(AuroraSpacing.space1),
                      children: [
                        Text(name, style: AuroraSubType.planName),
                        if (saveLabel != null)
                          StatusChip.done(label: saveLabel!),
                      ],
                    ),
                    Text(note, style: AuroraType.meta),
                  ],
                ),
              ),
              Text(price, style: AuroraSubType.planPrice),
            ],
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(AuroraSubSizes.radio),
      height: a.of(AuroraSubSizes.radio),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AuroraColors.ink : AuroraColors.inkCheckBorder,
          width: selected ? AuroraSubSizes.planRing : AuroraBorders.emphasis,
        ),
      ),
      child: selected
          ? Container(
              width: a.of(AuroraSubSizes.radioDot),
              height: a.of(AuroraSubSizes.radioDot),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.ink,
              ),
            )
          : null,
    );
  }
}
