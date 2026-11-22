// The toast context is the root navigator's, captured before any await: it
// outlives the row that started the action, and every use checks `mounted`.
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../home/widgets/overdue/completion_collapse.dart';
import '../../models/maintenance_task.dart';
import '../../models/quick_completion.dart';
import '../../models/task_schedule.dart';
import '../../providers/just_done_provider.dart';
import '../../providers/maintenance_tasks_provider.dart';
import '../../providers/offline_task_queue_provider.dart';
import '../../../../services/providers/service_providers.dart';
import '../../providers/tasks_today_provider.dart';
import '../../tasks_copy.dart';
import '../actions/task_actions.dart';
import '../actions/task_menu.dart';
import '../actions/task_quick_done.dart';
import 'offline_sync_slot.dart';
import 'task_row_item.dart';
import 'task_snooze_picker.dart';
import 'task_swipe_row.dart';

/// A [MaintenanceTask] as a row, wired the way every task row behaves: tap
/// opens the task, the circle marks it done, long-press opens the menu.
///
/// Marking done plays C1 without the pip (no Health card on this tab): the
/// circle fills, the title strikes, the row folds away, then the quick-done
/// sheet opens and the write follows.
///
/// A [projected] occurrence is a future repeat that is not scheduled yet; its
/// circle opens the task instead of marking anything done.
class TaskRowTile extends ConsumerStatefulWidget {
  const TaskRowTile({
    super.key,
    required this.task,
    this.date,
    this.showToday = true,
    this.projected = false,
  });

  final MaintenanceTask task;

  /// The date to show; defaults to the task's due date.
  final DateTime? date;

  /// Whether a task due today says "TODAY" (the Tasks tab groups them under a
  /// TODAY heading instead).
  final bool showToday;

  final bool projected;

  @override
  ConsumerState<TaskRowTile> createState() => _TaskRowTileState();
}

class _TaskRowTileState extends ConsumerState<TaskRowTile> {
  bool _completing = false;
  bool _snoozed = false;

  /// The server acked this row's offline check-off: it folds, with no sheet.
  bool _syncFold = false;

  void _open() => context.push(
    AppRoutes.maintenanceTaskDetail.replaceFirst(':taskId', widget.task.id),
  );

  Future<void> _afterFold() async {
    if (_syncFold) return; // synced offline check-off: the list refetches
    final context = this.context;
    await TaskQuickDone.run(context, ref, widget.task);
    // Undo (or a failed write) puts the row back: show it again.
    if (mounted) setState(() => _completing = false);
  }

  /// Swipe right: marks done at once (no sheet) and ends with the 5 s Undo.
  Future<void> _swipeDone() async {
    if (_offline) return _queueDone();
    final notifier = ref.read(maintenanceTasksProvider.notifier);
    final justDone = ref.read(justDoneProvider.notifier);
    final today = ref.read(tasksTodayProvider);
    final toast = Navigator.of(context, rootNavigator: true).context;
    final task = widget.task;
    final wasOverdue = TaskSchedule.isOverdue(task, today);
    final previous = notifier.markDoneLocally(task.id, on: today);
    if (previous == null) return;
    final undo = await TaskActions.commitDone(
      toast,
      notifier,
      previous,
      QuickCompletion(completedOn: today),
    );
    if (undo != null && wasOverdue) justDone.set(undo);
  }

  bool get _offline => !(ref.read(isOnlineProvider).value ?? true);

  /// Offline: the check-off is queued, the row waits with its dots. The
  /// quick-done sheet is skipped (its log details cannot be sent yet).
  Future<void> _queueDone() async {
    final queue = ref.read(offlineTaskQueueProvider.notifier);
    await queue.enqueue(widget.task.id, ref.read(tasksTodayProvider));
  }

  /// Swipe left: pick a day, push the task back (the existing "later" path)
  /// and show the return date in amber.
  Future<void> _swipeSnooze() async {
    final notifier = ref.read(maintenanceTasksProvider.notifier);
    final today = ref.read(tasksTodayProvider);
    final toast = Navigator.of(context, rootNavigator: true).context;
    final task = widget.task;
    final picked = await TaskSnoozePicker.show(
      context,
      taskName: task.name,
      today: today,
    );
    if (picked == null) return;
    if (mounted) setState(() => _snoozed = true);
    await TaskActions.pushBack(toast, notifier, task, picked);
    final moved = notifier.taskById(task.id)?.dueDate;
    if (mounted && (moved == null || TaskSchedule.dayOf(moved) != picked)) {
      setState(() => _snoozed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final today = ref.watch(tasksTodayProvider);
    final late = TaskSchedule.isOverdue(task, today);
    final shown = TaskSchedule.dayOf(widget.date ?? task.dueDate);
    final isToday = shown == today;
    final sync = ref.watch(
      offlineTaskQueueProvider.select((s) => s.statusOf(task.id)),
    );
    final offline = !(ref.watch(isOnlineProvider).value ?? true);
    ref.listen(offlineTaskQueueProvider.select((s) => s.statusOf(task.id)), (
      _,
      next,
    ) {
      if (next == RowSync.acked && !_completing) {
        setState(() {
          _syncFold = true;
          _completing = true;
        });
      }
    });
    final waiting = sync != RowSync.none;
    return TaskSwipeRow(
      instant: offline,
      enabled: !widget.projected && !_completing && !waiting,
      onDone: _swipeDone,
      onSnooze: _swipeSnooze,
      child: CompletionCollapse(
        completing: _completing,
        onCompleted: _afterFold,
        builder: (context, progress) => TaskRowItem(
          name: task.name,
          meta: sync == RowSync.queued
              ? TasksCopy.queuedMeta
              : sync == RowSync.acked
              ? TasksCopy.syncedMeta
              : TasksCopy.meta(task),
          late: late && !waiting,
          trailing: waiting ? OfflineSyncSlot(status: sync) : null,
          done: progress.active || waiting,
          snoozed: _snoozed,
          checkScale: progress.active ? progress.check : 1,
          chip: waiting
              ? null
              : late
              ? TasksCopy.daysLate(TaskSchedule.daysLate(task, today))
              : task.diyOrPro == DiyOrPro.professional
              ? TasksCopy.pro
              : null,
          date: waiting || late
              ? null
              : isToday && !widget.showToday
              ? null
              : isToday
              ? TasksCopy.todayLabel
              : TasksCopy.dateLabel(shown),
          checkLabel: TasksCopy.markDoneSemantics(task.name),
          onToggle: widget.projected
              ? _open
              : waiting
              ? () {
                  if (sync == RowSync.queued) {
                    ref.read(offlineTaskQueueProvider.notifier).cancel(task.id);
                  }
                }
              : offline
              ? _queueDone
              : () {
                  if (!_completing) setState(() => _completing = true);
                },
          onTap: _open,
          onLongPress: () => TaskMenu.show(context, ref, task),
        ),
      ),
    );
  }
}
