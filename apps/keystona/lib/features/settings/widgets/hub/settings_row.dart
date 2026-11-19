import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// One row of a Settings group: outlined icon tile, title, grey value at the
/// right edge, then a chevron. [onTap] null makes it a plain read-only row
/// (no chevron). [trailing] replaces the value (a PREMIUM pill, a spinner).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Ignored (no chevron) when [onTap] is null.
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tile = a.of(AuroraSettingsBSizes.rowTile);
    final end = trailing ??
        (value == null
            ? null
            : Text(
                value!,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AuroraSettingsBType.rowValue,
              ));
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraSettingsBSizes.rowMinHeight),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space4,
        ),
        child: Row(
          children: [
            Container(
              width: tile,
              height: tile,
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.tile,
                border: Border.all(
                  color: AuroraColors.inkBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: Icon(
                icon,
                size: a.of(AuroraSettingsBSizes.rowGlyph),
                color: AuroraColors.ink,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(title, style: AuroraSettingsBType.rowTitle),
                  ),
                  if (end != null) ...[
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Flexible(child: end),
                  ],
                ],
              ),
            ),
            if (onTap != null && showChevron) ...[
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                CupertinoIcons.chevron_forward,
                size: a.of(AuroraSettingsBSizes.chevron),
                color: AuroraColors.inkPlaceholder,
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return AuroraPressable(onTap: onTap, semanticLabel: title, child: content);
  }
}
