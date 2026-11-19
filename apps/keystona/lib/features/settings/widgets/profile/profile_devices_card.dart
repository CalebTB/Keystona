import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';
import '../hub/settings_pill.dart';

/// "SIGNED IN ON": this device with an olive THIS DEVICE pill, and the coral
/// "Sign out of other devices" action (per-device names arrive with push
/// tokens in Sprint 8).
class ProfileDevicesCard extends StatelessWidget {
  const ProfileDevicesCard({
    super.key,
    required this.onSignOutOthers,
    this.busy = false,
  });

  final VoidCallback onSignOutOthers;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final pad = a.symmetric(
      horizontal: AuroraSpacing.space6,
      vertical: AuroraSpacing.space5,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(SettingsCopy.signedInOn, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: ClipRRect(
            borderRadius: AuroraRadius.xl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: pad,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              SettingsHubCopy.thisDevice,
                              style: AuroraSettingsBType.rowTitle,
                            ),
                            Text(
                              SettingsHubCopy.activeNow,
                              style: AuroraType.meta,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: a.of(AuroraSpacing.space3)),
                      const Flexible(
                        child: SettingsPill(
                          label: SettingsCopy.thisDevice,
                          color: AuroraColors.olive,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  height: AuroraBorders.hairline,
                  thickness: AuroraBorders.hairline,
                  color: AuroraColors.inkBorder,
                ),
                AuroraPressable(
                  onTap: busy ? null : onSignOutOthers,
                  semanticLabel: SettingsHubCopy.signOutOthers,
                  enforceTouchTarget: true,
                  child: Padding(
                    padding: pad,
                    child: Text(
                      SettingsHubCopy.signOutOthers,
                      style: AuroraType.button.copyWith(
                        color: AuroraColors.coralDeep,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
