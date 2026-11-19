import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../models/plan_usage.dart';
import '../../settings_copy.dart';
import 'hub_usage_bar.dart';
import 'settings_pill.dart';

/// Coral-outline card for free users: plan line, trial pill, pitch, document
/// usage and the coral "See Premium" button. The whole card opens Premium.
class HubPremiumCard extends StatelessWidget {
  const HubPremiumCard({
    super.key,
    required this.documents,
    required this.onTap,
  });

  final PlanUsage documents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space5));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.banner,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Padding(
        padding: a.all(AuroraSpacing.space7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    SettingsHubCopy.premiumCardPlan,
                    style: AuroraType.label.copyWith(
                      color: AuroraColors.coralDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space3)),
                const Flexible(
                  child: SettingsPill(
                    label: SettingsHubCopy.premiumCardPill,
                    color: AuroraColors.coral,
                    filled: true,
                  ),
                ),
              ],
            ),
            gap,
            Text(
              SettingsHubCopy.premiumCardTitle,
              style: AuroraSettingsBType.cardTitle,
            ),
            gap,
            Text(
              SettingsHubCopy.premiumCardBody,
              style: AuroraSettingsBType.cardBody,
            ),
            gap,
            HubUsageBar(
              label: SettingsHubCopy.premiumCardDocuments,
              usage: documents,
            ),
            gap,
            PrimaryButton(
              label: SettingsHubCopy.premiumCardCta,
              onPressed: onTap,
              tone: AuroraButtonTone.coral,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
