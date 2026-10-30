import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/home_snapshot.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import 'new_dot.dart';

/// One row of "While you were away": a lime ringed dot on the left edge, an
/// icon tile, title, mono detail and a right label colored by [AwayItem.tone].
class AwayRow extends StatelessWidget {
  const AwayRow({super.key, required this.item, required this.onTap});

  final AwayItem item;
  final VoidCallback onTap;

  IconData get _icon => switch (item.kind) {
    AwayKind.task => Icons.home_outlined,
    AwayKind.warranty => Icons.description_outlined,
    AwayKind.project => Icons.done_all_rounded,
  };

  TextStyle get _trailing => switch (item.tone) {
    AwayTone.urgent => AuroraHomeTabCType.trailingUrgent,
    AwayTone.ended => AuroraHomeTabCType.trailingEnded,
    AwayTone.done => AuroraHomeTabCType.trailingDone,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final dot = a.of(AuroraHomeTabCSizes.awayRowDot);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '${item.title}. ${item.detail}. ${item.trailing}',
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: a.of(AuroraHomeTabSizes.rowPadH),
                vertical: a.of(AuroraHomeTabSizes.rowPadV),
              ),
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.lg,
                border: Border.all(
                  color: AuroraColors.inkBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: Row(
                children: [
                  _Tile(icon: _icon),
                  SizedBox(width: a.of(AuroraHomeTabSizes.rowIconGap)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraHomeTabType.rowTitle,
                        ),
                        SizedBox(height: a.of(AuroraHomeTabSizes.rowTextGap)),
                        Text(
                          item.detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraType.meta,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: a.of(AuroraHomeTabSizes.rowIconGap)),
                  Text(item.trailing, style: _trailing),
                ],
              ),
            ),
            Positioned(
              left: -a.of(AuroraHomeTabCSizes.awayRowDotOffset),
              top: 0,
              bottom: 0,
              child: Center(child: NewDot(size: dot)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraHomeTabCSizes.awayRowTile);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.sm,
        border: Border.all(
          color: AuroraColors.inkTileBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Icon(
        icon,
        size: a.of(AuroraHomeTabCSizes.awayTileGlyph),
        color: AuroraColors.ink,
      ),
    );
  }
}
