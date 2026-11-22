import 'package:flutter/material.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/tasks_year_data.dart';
import '../../tasks_copy.dart';
import '../tasks_tab/task_row_tile.dart';
import '../tasks_tab/tasks_group_section.dart';
import 'year_back_header.dart';
import 'year_chart.dart';
import 'year_copy.dart';
import 'year_month_pager.dart';
import 'year_system_field.dart';
import 'year_systems.dart';
import 'year_month_section.dart';

/// All tasks: overdue first, the year at a glance, then one month at a time.
/// Swipe left or right (or tap a bar) to change month.
class TasksYearContent extends StatelessWidget {
  const TasksYearContent({
    super.key,
    required this.data,
    required this.selected,
    required this.onSelect,
    required this.onQuery,
    required this.systems,
    required this.allCount,
    required this.system,
    required this.onSystem,
  });

  final TasksYearData data;
  final int selected;
  final ValueChanged<int> onSelect;
  final ValueChanged<String> onQuery;

  /// Systems for the picker, and the chosen one (D1).
  final List<YearSystem> systems;
  final int allCount;
  final String? system;
  final ValueChanged<String?> onSystem;

  void _select(BuildContext context, int index) {
    if (index == selected) return;
    AuroraHaptics.selection(context);
    onSelect(index);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final previous = selected > 0 ? data.months[selected - 1].month : null;
    final next = selected < data.months.length - 1
        ? data.months[selected + 1].month
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        YearBackHeader(
          eyebrow: system == null
              ? TasksCopy.yearEyebrow(data.openCount)
              : YearCopy.systemEyebrow(system!, data.openCount),
        ),
        gap,
        YearSystemField(
          systems: systems,
          allCount: allCount,
          picked: system,
          onPick: onSystem,
          onQuery: onQuery,
        ),
        if (data.overdue.isNotEmpty) ...[
          gap,
          TasksGroupSection(
            overdue: true,
            title: TasksCopy.overdueCount(data.overdue.length),
            rows: [
              for (final task in data.overdue)
                TaskRowTile(key: ValueKey(task.id), task: task),
            ],
          ),
        ],
        gap,
        YearChart(
          data: data,
          selected: selected,
          onSelect: (i) => _select(context, i),
        ),
        gap,
        YearMonthPager(
          count: data.months.length,
          selected: selected,
          onSelect: (i) => _select(context, i),
          pageBuilder: (_, i) => YearMonthSection(month: data.months[i]),
        ),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        Text(
          TasksCopy.swipeHint(previous, next),
          textAlign: TextAlign.center,
          style: AuroraType.meta.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
