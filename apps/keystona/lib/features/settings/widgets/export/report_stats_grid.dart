import 'package:flutter/widgets.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// One figure on the report card: a number over a mono caption.
typedef ReportStat = ({String value, String label});

/// The 2 x 2 tiles under the report description.
class ReportStatsGrid extends StatelessWidget {
  const ReportStatsGrid({super.key, required this.stats});

  /// Exactly four stats, row by row.
  final List<ReportStat> stats;

  @override
  Widget build(BuildContext context) {
    final gap = context.aurora.of(AuroraSettingsCSizes.statGap);
    return Column(
      spacing: gap,
      children: [
        for (var row = 0; row < stats.length; row += 2)
          IntrinsicHeight(
            child: Row(
              spacing: gap,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final stat in stats.skip(row).take(2))
                  Expanded(child: _StatTile(stat: stat)),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final ReportStat stat;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space4),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AuroraSettingsCType.statNumber,
          ),
          Text(stat.label, style: AuroraType.label),
        ],
      ),
    );
  }
}
