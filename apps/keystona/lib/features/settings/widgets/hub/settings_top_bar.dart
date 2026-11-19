import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';

/// "‹ Settings" back link at the left and an optional action at the right.
class SettingsTopBar extends StatelessWidget {
  const SettingsTopBar({super.key, required this.onBack, this.trailing});

  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: AuroraPressable(
            onTap: onBack,
            semanticLabel: 'Back to ${SettingsCopy.backToSettings}',
            enforceTouchTarget: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.chevron_back,
                  size: a.of(AuroraIconSizes.lg),
                  color: AuroraColors.ink,
                ),
                SizedBox(width: a.of(AuroraSpacing.space1)),
                Flexible(
                  child: Text(
                    SettingsCopy.backToSettings,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.button.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: a.of(AuroraSpacing.space5)),
          trailing!,
        ],
      ],
    );
  }
}
