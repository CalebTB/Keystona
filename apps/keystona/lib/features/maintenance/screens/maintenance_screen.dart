import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/offline_copy.dart';
import '../models/tasks_tab_data.dart';
import '../providers/just_done_provider.dart';
import '../providers/maintenance_tasks_provider.dart';
import '../providers/task_progress_provider.dart';
import '../providers/tasks_tab_provider.dart';
import '../tasks_copy.dart';
import '../widgets/tasks_tab/tasks_scroll_page.dart';
import '../widgets/tasks_tab/tasks_skeleton.dart';
import '../widgets/tasks_tab/tasks_tab_content.dart';

/// The Tasks tab (kit: Tasks, TasksCaughtUp): what is overdue, what is coming
/// this month, and a way into All tasks. Every row marks done, skips or opens
/// from one place; long-press opens the task menu.
class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  TaskGrouping _grouping = TaskGrouping.date;
  String _query = '';

  Future<void> _refresh() async {
    ref.read(justDoneProvider.notifier).set(null);
    ref.invalidate(taskProgressProvider);
    await ref.read(maintenanceTasksProvider.notifier).refresh();
  }

  Future<void> _pickGrouping() async {
    final choice = await AuroraSheet.actionSheet(
      context,
      title: TasksCopy.groupingTitle,
      actions: const [
        AuroraSheetAction(label: TasksCopy.byDate),
        AuroraSheetAction(label: TasksCopy.byArea),
      ],
    );
    if (choice == null || !mounted) return;
    setState(() => _grouping = TaskGrouping.values[choice]);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(maintenanceTasksProvider);
    final data = ref.watch(
      tasksTabDataProvider(grouping: _grouping, query: _query),
    );
    final loaded = tasks.hasValue;

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const OfflineBanner(detail: OfflineCopy.tasks, syncsQueue: true),
            Expanded(
              child: TasksScrollPage(
                onRefresh: _refresh,
                // Only the error view centers itself; swapping the sliver type while
                // loading would rebuild the switcher and lose its reveal.
                fillRemaining: !loaded && tasks.hasError,
                // C10: the sections fade up one after another (TasksTabContent wraps
                // each in an AuroraRevealItem).
                child: AuroraSkeletonSwitcher(
                  loading: !loaded && !tasks.hasError,
                  skeleton: const TasksSkeleton(),
                  child: loaded
                      ? TasksTabContent(
                          data: data,
                          grouping: _grouping,
                          onGrouping: _pickGrouping,
                          onQuery: (query) => setState(() => _query = query),
                          onAdd: () =>
                              context.push(AppRoutes.maintenanceCreate),
                          onSeeAll: () =>
                              context.push(AppRoutes.maintenanceAll),
                          onAddSystem: () =>
                              context.push(AppRoutes.homeSystems),
                        )
                      : ErrorView(
                          message: TasksCopy.loadError,
                          onRetry: () =>
                              ref.invalidate(maintenanceTasksProvider),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
