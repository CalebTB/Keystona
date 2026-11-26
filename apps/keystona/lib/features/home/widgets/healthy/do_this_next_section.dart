// The toast context is the root navigator's, captured before any await.
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/haptics.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../maintenance/models/maintenance_task.dart';
import '../../../maintenance/widgets/actions/task_menu.dart';
import '../../../maintenance/providers/maintenance_tasks_provider.dart';
import '../../../maintenance/widgets/actions/task_skip_sheet.dart';
import '../../home_copy.dart';
import '../../models/home_task.dart';
import '../../providers/home_provider.dart';
import '../../services/home_format.dart';
import '../overdue/health_pip.dart';
import 'do_this_next_card.dart';
import 'home_healthy_copy.dart';

/// "Do this next" for exactly one overdue task: Mark done (optimistic; saved
/// on the phone when offline), Not now (the existing skip sheet) and the
/// "1 more" row. The card stays on screen as "Done · will sync" after an
/// offline check-off, until Undo or until the phone is back online.
class DoThisNextSection extends ConsumerStatefulWidget {
  const DoThisNextSection({
    super.key,
    required this.task,
    required this.today,
    required this.online,
    required this.onMore,
    this.moreLabel,
  });

  /// The one overdue task; null when nothing is overdue.
  final HomeTask? task;
  final DateTime today;
  final bool online;
  final String? moreLabel;
  final VoidCallback onMore;

  @override
  ConsumerState<DoThisNextSection> createState() => _DoThisNextSectionState();
}

class _DoThisNextSectionState extends ConsumerState<DoThisNextSection> {
  /// The task checked off while offline, kept on screen as "Done · will sync".
  HomeTask? _held;
  HomeMarkDoneOutcome? _heldOutcome;
  final GlobalKey _markDoneKey = GlobalKey();

  @override
  void didUpdateWidget(DoThisNextSection old) {
    super.didUpdateWidget(old);
    if (widget.online && _held != null) {
      _held = null;
      _heldOutcome = null;
    }
  }

  Future<void> _markDone(HomeTask task) async {
    final notifier = ref.read(homeProvider.notifier);
    final toast = Navigator.of(context, rootNavigator: true).context;
    _flyPip();
    try {
      final outcome = await notifier.markDone(task.id);
      if (!mounted) return;
      if (outcome.queued) {
        setState(() {
          _held = task;
          _heldOutcome = outcome;
        });
      }
      SnackbarService.showUndo(
        toast,
        message: HomeCopy.markedDone,
        subtitle: outcome.queued ? HomeHealthyCopy.markedDoneQueuedSub : null,
        onUndo: () => _undo(notifier, outcome, toast),
      );
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(
        toast,
        HomeHealthyCopy.markDoneFailed,
        subtitle: HomeHealthyCopy.markDoneFailedSub,
      );
    }
  }

  /// C1: the lime pip leaves the Mark done button for the Health card, like
  /// the overdue card's. Nothing flies with Reduce Motion or no card.
  void _flyPip() {
    AuroraHaptics.success(context);
    final box = _markDoneKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    HealthPip.fly(context, box.localToGlobal(box.size.center(Offset.zero)));
  }

  Future<void> _undo(
    HomeNotifier notifier,
    HomeMarkDoneOutcome outcome,
    BuildContext toast,
  ) async {
    try {
      await notifier.undoMarkDone(outcome);
      if (mounted && _heldOutcome == outcome) {
        setState(() {
          _held = null;
          _heldOutcome = null;
        });
      }
    } catch (_) {
      SnackbarService.showError(toast, HomeHealthyCopy.undoFailed);
    }
  }

  void _undoHeld() {
    final outcome = _heldOutcome;
    if (outcome == null) return;
    _undo(
      ref.read(homeProvider.notifier),
      outcome,
      Navigator.of(context, rootNavigator: true).context,
    );
  }

  Future<void> _notNow(HomeTask task) async {
    final notifier = ref.read(homeProvider.notifier);
    final List<MaintenanceTask> tasks;
    try {
      tasks = await ref.read(maintenanceTasksProvider.future);
    } catch (_) {
      return; // Tasks are not reachable (offline): Not now needs them.
    }
    if (!mounted) return;
    final match = tasks.where((t) => t.id == task.id);
    if (match.isEmpty) return;
    final acted = await TaskSkipSheet.show(context, ref, match.first);
    if (acted) await notifier.refresh();
  }

  void _menu(HomeTask task) {
    final tasks = ref.read(maintenanceTasksProvider).value;
    final match = tasks?.where((t) => t.id == task.id);
    if (match == null || match.isEmpty) return;
    TaskMenu.show(context, ref, match.first);
  }

  @override
  Widget build(BuildContext context) {
    final queued = _held != null;
    final task = _held ?? widget.task;
    if (task == null) return const SizedBox.shrink();
    final gap = context.aurora.of(AuroraHomeTabSizes.sectionGap);
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: DoThisNextCard(
        title: task.name,
        description: task.description,
        overdueLabel: HomeFormat.overduePill(task, widget.today),
        meta: HomeFormat.doThisNextMeta(task),
        moreLabel: widget.online ? widget.moreLabel : null,
        onMore: widget.onMore,
        note: widget.online
            ? null
            : queued
            ? HomeCopy.queuedNote
            : HomeCopy.offlineNote,
        queued: queued,
        markDoneKey: _markDoneKey,
        onMarkDone: queued ? _undoHeld : () => _markDone(task),
        onNotNow: () => _notNow(task),
        onLongPress: () => _menu(task),
      ),
    );
  }
}
