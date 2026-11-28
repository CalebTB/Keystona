import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/theme/aurora_motion.dart';
import '../../../services/providers/service_providers.dart';
import '../../home/providers/home_offline_queue.dart';
import '../../home/providers/home_provider.dart';
import '../../home/providers/home_task_completer_provider.dart';
import '../../home/providers/home_user_provider.dart';
import '../../home/services/home_format.dart';
import 'home_health_score_provider.dart';
import '../services/task_error_reporter.dart';
import 'maintenance_tasks_provider.dart';

part 'offline_task_queue_provider.g.dart';

/// What a task row shows about the offline queue (D9).
enum RowSync {
  /// Nothing waiting for this task.
  none,

  /// Checked off offline: three waiting dots until the server says yes.
  queued,

  /// The server said yes: lime check, then the row folds.
  acked,
}

/// The banner's phase.
enum SyncBannerPhase { hidden, offline, syncing, allSynced }

@immutable
class OfflineQueueState {
  const OfflineQueueState({
    this.queued = const {},
    this.acked = const {},
    this.phase = SyncBannerPhase.hidden,
    this.syncing = 0,
    this.rejections = 0,
  });

  /// Task ids really sitting in the queue.
  final Set<String> queued;

  /// Task ids the server acknowledged in this drain, still showing lime.
  final Set<String> acked;
  final SyncBannerPhase phase;

  /// How many changes the running drain is sending.
  final int syncing;

  /// Counts up for every rejected change; the screen shows a message.
  final int rejections;

  RowSync statusOf(String taskId) => acked.contains(taskId)
      ? RowSync.acked
      : queued.contains(taskId)
      ? RowSync.queued
      : RowSync.none;

  OfflineQueueState copyWith({
    Set<String>? queued,
    Set<String>? acked,
    SyncBannerPhase? phase,
    int? syncing,
    int? rejections,
  }) => OfflineQueueState(
    queued: queued ?? this.queued,
    acked: acked ?? this.acked,
    phase: phase ?? this.phase,
    syncing: syncing ?? this.syncing,
    rejections: rejections ?? this.rejections,
  );
}

/// The Tasks tab's view of the offline queue (the same per-user queue Home
/// uses): which rows are waiting, which just synced, and the banner. Dots only
/// while an entry is really in the queue, lime only after a server ack.
///
/// It lives for the whole session on purpose and is rebuilt (so reset) when
/// the signed-in user changes; the queue itself is cleared on sign-out by
/// `clearHomeLocalData`.
@Riverpod(keepAlive: true)
class OfflineTaskQueue extends _$OfflineTaskQueue {
  HomeOfflineQueue? _queue;
  Timer? _hold;

  @override
  OfflineQueueState build() {
    final userId = ref.watch(homeUserIdProvider);
    // Null until the first connectivity reading: an unknown network is not
    // "online" (a launch without network would try to send and fail).
    bool? online;
    ref.onDispose(() => _hold?.cancel());

    final sub = HomeOfflineQueue.events.listen((e) {
      if (e.userId == userId) _onEvent(e);
    });
    ref.onDispose(sub.cancel);

    ref.listen(homeLocalStoreProvider, (_, next) {
      _queue = next.value?.queue;
      _load();
    });
    ref.listen(isOnlineProvider, (_, next) {
      final now = next.value;
      if (now == null || now == online) return;
      online = now;
      if (!ref.mounted) return;
      if (now) {
        _drain();
      } else {
        _setPhase(
          state.queued.isEmpty
              ? SyncBannerPhase.hidden
              : SyncBannerPhase.offline,
        );
      }
    });
    // Not during build: a provider must not change its own state there.
    Future.microtask(() {
      if (!ref.mounted) return;
      _queue = ref.read(homeLocalStoreProvider).value?.queue;
      online = ref.read(isOnlineProvider).value;
      _load();
    });
    return const OfflineQueueState();
  }

  void _load() {
    final q = _queue;
    if (q == null) return;
    final ids = q.pendingTaskIds;
    if (ids.isEmpty) return;
    state = state.copyWith(queued: ids);
    final online = ref.read(isOnlineProvider).value;
    if (online == null) return; // the connectivity listener decides
    if (online) {
      _drain();
    } else {
      _setPhase(SyncBannerPhase.offline);
    }
  }

  void _setPhase(SyncBannerPhase phase) {
    if (!ref.mounted || state.phase == phase) return;
    state = state.copyWith(phase: phase);
  }

  void _onEvent(QueueEvent e) {
    if (!ref.mounted) return;
    switch (e.kind) {
      case QueueEventKind.enqueued:
        state = state.copyWith(queued: {...state.queued, e.taskId!});
        if (!(ref.read(isOnlineProvider).value ?? true)) {
          _setPhase(SyncBannerPhase.offline);
        }
      case QueueEventKind.removed:
        final next = {...state.queued}..remove(e.taskId);
        state = state.copyWith(queued: next);
        if (next.isEmpty && state.phase == SyncBannerPhase.offline) {
          _setPhase(SyncBannerPhase.hidden);
        }
      case QueueEventKind.drainStart:
        _hold?.cancel();
        state = state.copyWith(
          syncing: e.count,
          phase: SyncBannerPhase.syncing,
        );
      case QueueEventKind.acked:
        state = state.copyWith(
          queued: {...state.queued}..remove(e.taskId),
          acked: {...state.acked, e.taskId!},
        );
      case QueueEventKind.rejected:
        state = state.copyWith(
          queued: {...state.queued}..remove(e.taskId),
          rejections: state.rejections + 1,
        );
      case QueueEventKind.drainEnd:
        _finish(e.count);
    }
  }

  /// A drain is over: "All synced" if something synced, then the list
  /// refetches once the rows have folded and the banner leaves.
  void _finish(int synced) {
    final rest = state.queued.isNotEmpty;
    if (synced == 0) {
      _setPhase(rest ? SyncBannerPhase.offline : SyncBannerPhase.hidden);
      return;
    }
    _setPhase(SyncBannerPhase.allSynced);
    _hold?.cancel();
    _hold = Timer(AuroraMotionOffline.settle, () {
      if (!ref.mounted) return;
      state = state.copyWith(acked: const {});
      ref.invalidate(maintenanceTasksProvider);
      ref.invalidate(homeHealthScoreProvider);
      ref.invalidate(homeProvider);
      _hold = Timer(AuroraMotionOffline.bannerHold, () {
        _setPhase(
          state.queued.isEmpty
              ? SyncBannerPhase.hidden
              : SyncBannerPhase.offline,
        );
      });
    });
  }

  Future<void> _drain() async {
    final q = _queue;
    if (q == null || q.all().isEmpty) return;
    // Nothing else watches the completer while the Tasks tab is closed.
    final hold = ref.listen(homeTaskCompleterProvider, (_, _) {});
    try {
      final completer = ref.read(homeTaskCompleterProvider);
      await q.replay(
        (e) => completer.complete(e.taskId, e.completedOn),
        onError: (e, stack) =>
            TaskErrorReporter.report(e, stack, where: 'offline_queue_replay'),
      );
    } catch (e, stack) {
      TaskErrorReporter.report(e, stack, where: 'offline_queue_drain');
    } finally {
      hold.close();
    }
  }

  /// Checks [taskId] off while offline. Returns false when it was already
  /// waiting.
  Future<bool> enqueue(String taskId, DateTime today) async {
    final q = _queue ?? (await ref.read(homeLocalStoreProvider.future))?.queue;
    if (q == null) return false;
    _queue = q;
    return q.enqueue(taskId, HomeFormat.dateOnly(today));
  }

  /// Takes a waiting check-off back (the row returns to normal).
  Future<void> cancel(String taskId) async {
    final q = _queue;
    if (q == null) return;
    for (final e in q.all().where((e) => e.taskId == taskId)) {
      await q.remove(e.taskId, e.completedOn);
    }
  }
}
