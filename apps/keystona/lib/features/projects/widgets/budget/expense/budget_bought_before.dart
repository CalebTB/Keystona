import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_summary.dart';

/// The words of a "Bought before" suggestion.
class BoughtBeforeOffer {
  const BoughtBeforeOffer({
    required this.title,
    required this.meta,
    required this.unitPrice,
    required this.unit,
    required this.vendor,
  });

  /// Null when the earlier purchase has no unit price to offer.
  static BoughtBeforeOffer? from(BoughtBefore? b) {
    final price = b?.unitPrice;
    if (b == null || price == null) return null;
    final unit = b.unit ?? 'each';
    final qty = b.quantity;
    return BoughtBeforeOffer(
      title: BudgetCopy.boughtBefore(BudgetFormat.money2(price), unit),
      meta: BudgetCopy.boughtBeforeMeta(
        (b.vendor ?? '').toUpperCase(),
        b.purchasedOn == null ? '' : BudgetFormat.dayUpper(b.purchasedOn!),
        qty == null ? '' : BudgetCopy.ofThem(BudgetFormat.quantity(qty)),
      ),
      unitPrice: price,
      unit: unit,
      vendor: b.vendor ?? '',
    );
  }

  final String title;
  final String meta;
  final double unitPrice;
  final String unit;
  final String vendor;
}

/// "Bought before · $4.28 each / VALLEY LUMBER · JUN 21 · 30 OF THEM" with a
/// "Use" action that fills price, unit and store.
class BudgetBoughtBefore extends StatelessWidget {
  const BudgetBoughtBefore({
    super.key,
    required this.offer,
    required this.onUse,
  });

  final BoughtBeforeOffer offer;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onUse,
      semanticLabel: '${offer.title}. ${BudgetCopy.use}',
      child: Container(
        constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space4,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: AuroraColors.cobaltBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(offer.title, style: AuroraType.rowTitle),
                  if (offer.meta.isNotEmpty) ...[
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(offer.meta, style: AuroraType.meta),
                  ],
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Text(
              BudgetCopy.use,
              style: AuroraType.button.copyWith(color: AuroraColors.cobalt),
            ),
          ],
        ),
      ),
    );
  }
}
