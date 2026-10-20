import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_c.dart';
import '../../../../core/theme/aurora_home_shared.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../item_done_copy.dart';

/// A row of the Done tab: olive check, the title, a meta line and the cost at
/// the right edge. A finished task reads "JUL 6 · YOU"; a service-log entry
/// leads with its kind ("REPAIR · FEB 2025 · SUMMIT") and may carry the
/// "UNDER WARRANTY" marker under it. Tappable when [onTap] is given.
class ItemDoneTile extends StatelessWidget {
  const ItemDoneTile({
    super.key,
    required this.title,
    required this.meta,
    this.costLabel,
    this.underWarranty = false,
    this.onTap,
  });

  final String title;
  final String meta;

  /// "$22" at the right edge; null when no cost was recorded.
  final String? costLabel;
  final bool underWarranty;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tile = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        child: Row(
          children: [
            Container(
              width: a.of(AuroraHomeCSizes.doneCheck),
              height: a.of(AuroraHomeCSizes.doneCheck),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.olive,
              ),
              child: Icon(
                Icons.check,
                size: a.of(AuroraIconSizes.xs),
                color: AuroraColors.lime,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AuroraHomeType.entryTitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    meta,
                    style: AuroraType.meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (underWarranty) ...[
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      ItemDoneCopy.underWarranty,
                      style: AuroraType.meta.copyWith(color: AuroraColors.olive),
                    ),
                  ],
                ],
              ),
            ),
            if (costLabel != null) ...[
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Text(costLabel!, style: AuroraHomeType.entryTitle),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return tile;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: ItemDoneCopy.openEntry(title),
      enforceTouchTarget: true,
      child: tile,
    );
  }
}
