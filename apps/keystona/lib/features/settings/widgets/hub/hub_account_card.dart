import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import 'settings_avatar.dart';

/// Ink card at the top of the Hub: initial, name, email and the owner line.
class HubAccountCard extends StatelessWidget {
  const HubAccountCard({
    super.key,
    required this.initial,
    required this.name,
    required this.email,
    required this.ownerLine,
    required this.onTap,
  });

  final String initial;
  final String name;
  final String email;
  final String ownerLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: name,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AuroraColors.ink,
          borderRadius: AuroraRadius.banner,
        ),
        child: Padding(
          padding: a.all(AuroraSpacing.space7),
          child: Row(
            children: [
              SettingsAvatar(
                initial: initial,
                diameter: AuroraSettingsBSizes.hubAvatar,
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraSettingsBType.cardTitle.copyWith(
                        color: AuroraColors.paper,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.body.copyWith(
                          color: AuroraOnInk.secondary,
                        ),
                      ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      ownerLine,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.labelSm.copyWith(
                        color: AuroraSettingsBColors.onInkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                CupertinoIcons.chevron_forward,
                size: a.of(AuroraSettingsBSizes.chevron),
                color: AuroraSettingsBColors.onInkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
