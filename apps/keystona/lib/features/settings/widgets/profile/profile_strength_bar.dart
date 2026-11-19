import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// Four segments that fill as the password gets stronger: coral, amber,
/// cobalt, olive. The word (TOO SHORT .. STRONG) is shown by the field helper.
class ProfileStrengthBar extends StatelessWidget {
  const ProfileStrengthBar({super.key, required this.score});

  /// 0..4 (see `PasswordStrength.score`).
  final int score;

  Color get _fill => switch (score) {
    1 => AuroraColors.coral,
    2 => AuroraColors.amber,
    3 => AuroraColors.cobalt,
    _ => AuroraColors.olive,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < AuroraSettingsBRules.strengthMax; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSpacing.space1)),
            Expanded(
              child: Container(
                height: a.of(AuroraSettingsBSizes.strengthSegment),
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.bar,
                  color: i < score ? _fill : AuroraColors.inkDisabledFill,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
