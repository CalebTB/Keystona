import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';

/// Log out (outlined, full width), the coral "Delete account" link and the
/// version line.
class HubFooter extends StatelessWidget {
  const HubFooter({
    super.key,
    required this.versionLine,
    required this.onLogOut,
    required this.onDelete,
  });

  final String versionLine;
  final VoidCallback onLogOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraPressable(
          onTap: onLogOut,
          semanticLabel: SettingsCopy.logOut,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.full,
              border: Border.all(
                color: AuroraColors.inkBorderStrong,
                width: AuroraBorders.emphasis,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: a.minControl(AuroraSizes.buttonHeightLg),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.arrow_right_square,
                      size: a.of(AuroraIconSizes.md),
                      color: AuroraColors.ink,
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Flexible(
                      child: Text(
                        SettingsCopy.logOut,
                        style: AuroraType.sheetTitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraPressable(
          onTap: onDelete,
          semanticLabel: SettingsCopy.deleteAccount,
          enforceTouchTarget: true,
          child: Center(
            child: Text(
              SettingsCopy.deleteAccount,
              style: AuroraType.button.copyWith(color: AuroraColors.coralDeep),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Text(versionLine, textAlign: TextAlign.center, style: AuroraType.meta),
      ],
    );
  }
}
