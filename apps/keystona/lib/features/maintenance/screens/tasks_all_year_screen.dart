import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_tasks_a.dart';
import '../../../core/widgets/error_view.dart';
import '../models/maintenance_task.dart';
import '../providers/maintenance_tasks_provider.dart';
import '../models/tasks_year_data.dart';
import '../providers/tasks_today_provider.dart';
import '../tasks_copy.dart';
import '../widgets/tasks_tab/tasks_scroll_page.dart';
import '../widgets/year/tasks_year_content.dart';
import '../widgets/year/year_systems.dart';
import '../widgets/year/tasks_year_skeleton.dart';

/// All tasks (kit: TasksAllYear): every task over the next 12 months, one
/// month at a time under a year-at-a-glance chart.
class TasksAllYearScreen extends ConsumerStatefulWidget {
  const TasksAllYearScreen({super.key});

  @override
  ConsumerState<TasksAllYearScreen> createState() => _TasksAllYearScreenState();
}

class _TasksAllYearScreenState extends ConsumerState<TasksAllYearScreen> {
  int _selected = 0;
  String _query = '';
  String? _system;

  TasksYearData _data(List<MaintenanceTask> all, DateTime today) =>
      TasksYearData.from(
        YearSystems.scope(all, _system),
        today: today,
        query: _query,
      );

  /// Picks a system (or none) and jumps to the next month that has one.
  void _pickSystem(String? system, List<MaintenanceTask> all, DateTime today) {
    setState(() {
      _system = system;
      _selected = YearSystems.monthToShow(_data(all, today), _selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(maintenanceTasksProvider);
    final today = ref.watch(tasksTodayProvider);
    final all = tasks.value ?? const <MaintenanceTask>[];
    final data = _data(all, today);
    final loaded = tasks.hasValue;

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: TasksScrollPage(
        topPadding: AuroraTasksA.pushedPageTop,
        onRefresh: ref.read(maintenanceTasksProvider.notifier).refresh,
        fillRemaining: !loaded,
        child: loaded
            ? TasksYearContent(
                data: data,
                selected: _selected.clamp(0, data.months.length - 1),
                onSelect: (index) => setState(() => _selected = index),
                onQuery: (query) => setState(() => _query = query),
                systems: YearSystems.of(all, today: today),
                allCount: TasksYearData.from(all, today: today).openCount,
                system: _system,
                onSystem: (s) => _pickSystem(s, all, today),
              )
            : tasks.hasError
            ? ErrorView(
                message: TasksCopy.loadError,
                onRetry: () => ref.invalidate(maintenanceTasksProvider),
              )
            : const TasksYearSkeleton(),
      ),
    );
  }
}
