import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';

/// Back link, mono eyebrow and title at the top of the Export screen.
class ExportHeader extends StatelessWidget {
  const ExportHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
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
        Text(SettingsCopy.eyebrowData, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Text(SettingsCopy.exportTitle, style: AuroraSettingsCType.title),
      ],
    );
  }
}
