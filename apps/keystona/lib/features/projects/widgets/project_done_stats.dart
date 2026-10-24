import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_done_view.dart';
import '../presenters/project_tone.dart';
import '../services/project_status_service.dart';

/// Three stat cards (money, time, phases). They stack at large text sizes.
class ProjectDoneStats extends StatelessWidget {
  const ProjectDoneStats({super.key, required this.stats});

  final List<DoneStat> stats;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = a.of(AuroraSpacing.space3);
    if (a.textScale > AuroraProjectSizes.stackTextScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            _StatCard(stat: stats[i]),
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(child: _StatCard(stat: stats[i])),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final DoneStat stat;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = stat.tone == StatusTone.neutral
        ? AuroraColors.ink
        : ProjectTone.text(stat.tone);
    return Container(
      padding: a.all(AuroraSpacing.space5),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.lg,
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
            style: AuroraProjectType.statValue.copyWith(color: color),
          ),
          SizedBox(height: a.of(AuroraSpacing.space1)),
          Text(stat.caption, style: AuroraType.meta),
        ],
      ),
    );
  }
}
