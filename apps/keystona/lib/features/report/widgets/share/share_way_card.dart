import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// One way to share (link, PDF, QR): icon tile, title and a line of help.
/// Selected = ink ring and an ink icon tile. A disabled card is dimmed and
/// does nothing.
class ShareWayCard extends StatelessWidget {
  const ShareWayCard({
    super.key,
    required this.icon,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final bool selected;

  /// Null disables the card.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final enabled = onTap != null;
    final ink = selected ? AuroraColors.paper : AuroraColors.ink;
    final card = AuroraPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$title, $sub',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space5,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: selected ? AuroraColors.ink : AuroraColors.inkBorder,
            width: selected ? AuroraReportC.wayBorder : AuroraBorders.regular,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: a.of(AuroraReportC.wayIconBox),
              height: a.of(AuroraReportC.wayIconBox),
              decoration: BoxDecoration(
                color: selected ? AuroraColors.ink : AuroraColors.paper,
                borderRadius: AuroraRadius.md,
                border: selected
                    ? null
                    : Border.all(color: AuroraColors.inkBorder),
              ),
              child: Icon(
                icon,
                size: a.of(AuroraReportC.wayIconGlyph),
                color: ink,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AuroraType.rowTitle),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    sub,
                    style: AuroraType.bodySm.copyWith(
                      color: AuroraColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return enabled
        ? card
        : Opacity(opacity: AuroraReportC.disabledOpacity, child: card);
  }
}
