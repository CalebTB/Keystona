import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_a.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// A topic tile ("Getting started / 2 ARTICLES"). Selected = 2 pt ink ring.
class HelpTopicTile extends StatelessWidget {
  const HelpTopicTile({
    super.key,
    required this.name,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$name, $count',
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: selected ? AuroraColors.ink : AuroraColors.inkBorderStrong,
            width: selected
                ? AuroraSettingsASizes.selectedRing
                : AuroraBorders.regular,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSettingsBSizes.topicMinHeight),
          ),
          child: Padding(
            padding: a.symmetric(
              horizontal: AuroraSpacing.space6,
              vertical: AuroraSpacing.space5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: AuroraType.buttonSm.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(count, style: AuroraType.meta),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
