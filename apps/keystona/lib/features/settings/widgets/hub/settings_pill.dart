import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';

/// Small mono pill: filled (coral "30 DAYS FREE") or outlined (olive
/// "THIS DEVICE", coral "PREMIUM" with a lock).
class SettingsPill extends StatelessWidget {
  const SettingsPill({
    super.key,
    required this.label,
    required this.color,
    this.filled = false,
    this.icon,
  });

  final String label;
  final Color color;
  final bool filled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final foreground = filled ? AuroraColors.paper : color;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled ? color : null,
        borderRadius: AuroraRadius.full,
        border: filled
            ? null
            : Border.all(color: color, width: AuroraBorders.emphasis),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSettingsBSizes.pillH,
          vertical: AuroraSettingsBSizes.pillV,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: a.of(AuroraSettingsBSizes.lockGlyph),
                color: foreground,
              ),
              SizedBox(width: a.of(AuroraSettingsBSizes.pillV * 2)),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraSharedType.pill.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
