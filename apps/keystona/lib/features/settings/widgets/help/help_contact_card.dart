import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_a.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';

/// Cobalt-outline "Still stuck? Email us" card.
class HelpContactCard extends StatelessWidget {
  const HelpContactCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final circle = a.of(AuroraSettingsASizes.contactCircle);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: SettingsCopy.helpStuck,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Padding(
          padding: a.all(AuroraSpacing.space6),
          child: Row(
            children: [
              Container(
                width: circle,
                height: circle,
                decoration: const BoxDecoration(
                  color: AuroraColors.cobalt,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.mail,
                  size: a.of(AuroraSettingsBSizes.contactGlyph),
                  color: AuroraColors.paper,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SettingsCopy.helpStuck,
                      style: AuroraType.button.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(SettingsCopy.helpReply, style: AuroraType.meta),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
