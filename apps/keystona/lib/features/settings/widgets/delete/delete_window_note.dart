import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../settings_copy.dart';

/// Outline box: "30 days to change your mind. Log back in before Nov 4 ...".
class DeleteWindowNote extends StatelessWidget {
  const DeleteWindowNote({super.key, required this.untilDate});

  /// Display date ("Nov 4").
  final String untilDate;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final body = AuroraType.body.copyWith(color: AuroraColors.inkBody);
    return Container(
      padding: a.all(AuroraSpacing.space5),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: a.of(AuroraSpacing.space4),
        children: [
          Icon(
            CupertinoIcons.calendar,
            size: a.of(AuroraSettingsCSizes.windowGlyph),
            color: AuroraColors.cobalt,
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: body,
                children: [
                  TextSpan(
                    text: SettingsDataCopy.deleteWindowBold,
                    style: body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AuroraColors.ink,
                    ),
                  ),
                  TextSpan(text: SettingsDataCopy.deleteWindowRest(untilDate)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
