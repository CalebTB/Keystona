import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../settings_copy.dart';

/// Coral-outline lock pill: this export needs Premium.
class ExportPremiumPill extends StatelessWidget {
  const ExportPremiumPill({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space2),
        vertical: a.of(AuroraSpacing.space1) / 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.lock,
            size: a.of(AuroraSettingsCSizes.pillLock),
            color: AuroraColors.coralDeep,
          ),
          SizedBox(width: a.of(AuroraSpacing.space1)),
          Flexible(
            child: Text(
              SettingsCopy.premiumPill,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.labelSm.copyWith(
                color: AuroraColors.coralDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
