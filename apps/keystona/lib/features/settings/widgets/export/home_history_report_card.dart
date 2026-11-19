import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../settings_copy.dart';
import 'export_premium_pill.dart';
import 'report_preview.dart';
import 'report_stats_grid.dart';

/// The coral-outline Home History Report card: preview, pitch, four figures
/// and the one coral action on the screen.
class HomeHistoryReportCard extends StatelessWidget {
  const HomeHistoryReportCard({
    super.key,
    required this.stats,
    required this.isPremium,
    required this.onPressed,
  });

  final List<ReportStat> stats;

  /// Premium users see "Build my report"; free users see the lock pill and
  /// "Unlock with Premium".
  final bool isPremium;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: SettingsDataCopy.reportTitle,
      child: Container(
        padding: a.all(AuroraSpacing.space7),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.banner,
          border: Border.all(
            color: AuroraColors.coral,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Column(
          spacing: a.of(AuroraSpacing.space6),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: a.of(AuroraSpacing.space6),
              children: [
                const ReportPreview(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: a.of(AuroraSpacing.space2),
                    children: [
                      Text(
                        SettingsDataCopy.reportTitle,
                        style: AuroraSettingsCType.cardTitle,
                      ),
                      Text(
                        SettingsDataCopy.reportBody,
                        style: AuroraType.body.copyWith(
                          color: AuroraColors.inkBody,
                        ),
                      ),
                      if (!isPremium) const ExportPremiumPill(),
                    ],
                  ),
                ),
              ],
            ),
            ReportStatsGrid(stats: stats),
            PrimaryButton(
              label: isPremium
                  ? SettingsDataCopy.openReport
                  : SettingsDataCopy.unlockPremium,
              tone: AuroraButtonTone.coral,
              expand: true,
              onPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }
}
