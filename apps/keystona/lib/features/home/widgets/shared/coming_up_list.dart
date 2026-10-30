import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../models/home_task.dart';
import '../../services/home_format.dart';

/// Coming up rows (a task, its mono meta and its date), then either "See all
/// N tasks" or, while setting up, a note. Today's row has the navy outline
/// and a TODAY pill.
class ComingUpList extends StatelessWidget {
  const ComingUpList({
    super.key,
    required this.tasks,
    required this.total,
    required this.today,
    required this.onTask,
    required this.onSeeAll,
    this.showNote = false,
  });

  final List<HomeTask> tasks;

  /// All tasks due in the next 30 days.
  final int total;
  final DateTime today;
  final ValueChanged<HomeTask> onTask;
  final VoidCallback onSeeAll;

  /// Replaces "See all" with the "That's all for now" note.
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    if (tasks.isEmpty) {
      return Text(HomeCopy.comingUpEmpty, style: AuroraHomeTabType.note);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in tasks) ...[
          _ComingUpRow(task: t, today: today, onTap: () => onTask(t)),
          SizedBox(height: a.of(AuroraHomeTabSizes.rowGap)),
        ],
        if (showNote)
          Text(HomeCopy.comingUpNote, style: AuroraHomeTabType.note)
        else
          AuroraPressable(
            onTap: onSeeAll,
            semanticLabel: HomeCopy.seeAll(total),
            child: Container(
              constraints: BoxConstraints(
                minHeight: a.minControl(AuroraHomeTabSizes.seeAllMin),
              ),
              alignment: Alignment.center,
              child: Text(
                HomeCopy.seeAll(total),
                style: AuroraHomeTabType.link,
              ),
            ),
          ),
      ],
    );
  }
}

class _ComingUpRow extends StatelessWidget {
  const _ComingUpRow({
    required this.task,
    required this.today,
    required this.onTap,
  });

  final HomeTask task;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final isToday = HomeFormat.daysBetween(today, task.dueDate) == 0;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: task.name,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraHomeTabSizes.rowPadH),
          vertical: a.of(AuroraHomeTabSizes.rowPadV),
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: isToday ? AuroraColors.ink : AuroraColors.inkBorder,
            width: isToday ? AuroraBorders.emphasis : AuroraBorders.regular,
          ),
        ),
        child: Row(
          children: [
            _Tile(icon: Icons.check_circle_outline_rounded),
            SizedBox(width: a.of(AuroraHomeTabSizes.rowIconGap)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraHomeTabType.rowTitle.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: a.of(AuroraHomeTabSizes.rowTextGap)),
                  Text(
                    HomeFormat.upcomingMeta(task, today),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.meta,
                  ),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraHomeTabSizes.rowIconGap)),
            if (isToday)
              const _TodayPill()
            else
              Text(
                HomeFormat.shortDate(task.dueDate),
                style: AuroraHomeTabType.rowDate,
              ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraSizes.iconTile);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.sm,
        border: Border.all(
          color: AuroraColors.inkTileBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Icon(
        icon,
        size: a.of(AuroraHomeTabSizes.rowTileGlyph),
        color: AuroraColors.ink,
      ),
    );
  }
}

class _TodayPill extends StatelessWidget {
  const _TodayPill();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space3),
        vertical: a.of(AuroraSpacing.space1),
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.ink,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        HomeCopy.today,
        style: AuroraSharedType.pill.copyWith(
          fontWeight: FontWeight.w700,
          color: AuroraColors.ink,
        ),
      ),
    );
  }
}
