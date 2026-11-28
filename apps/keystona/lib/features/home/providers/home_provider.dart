import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/providers/service_providers.dart';
import '../../maintenance/models/task_log_draft.dart';
import '../../maintenance/providers/home_health_score_provider.dart';
import '../../maintenance/providers/maintenance_tasks_provider.dart';
import '../../maintenance/services/task_error_reporter.dart';
import '../models/home_snapshot.dart';
import '../services/home_format.dart';
import 'home_local_store.dart';
import 'home_repository_provider.dart';
import 'home_session_provider.dart';
import 'home_snapshot_overlay.dart';
import 'home_task_completer_provider.dart';
import 'home_user_provider.dart';
import 'time_zone_sync_provider.dart';

part 'home_provider.g.dart';

/// What a "Mark done" tap did, for the Undo snackbar and the button label.
class HomeMarkDoneOutcome {
  const HomeMarkDoneOutcome({
    required this.taskId,
    required this.completedOn,
    required this.previous,
    required this.queued,
    this.receipt,
  });

  final String taskId;
  final DateTime completedOn;

  /// The snapshot before the tap, put back by Undo.
  final HomeSnapshot previous;

  /// True when offline: saved on the phone, syncs later ("Done · will sync").
  final bool queued;
  final CompletionReceipt? receipt;
}

/// The Home tab's snapshot.
///
/// Offline it serves the cached snapshot (with `online: false` and its last
/// synced time); on reconnect it replays the queued completions and reloads.
/// Writes are optimistic: the local state changes first (never
/// `AsyncLoading`), the database after, and a failed write puts the old state
/// back and rethrows for the screen's snackbar.
@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  Future<HomeSnapshot> build() async {
    final repo = ref.watch(homeRepositoryProvider);
    ref.watch(homeTaskCompleterProvider);
    final online = ref.watch(isOnlineProvider).value ?? true;
    final store = await ref.watch(homeLocalStoreProvider.future);

    if (!online) {
      final cached = store?.cache.load();
      if (cached != null) {
        return _queued(cached.copyWith(online: false), store);
      }
    }
    if (store != null && online) await _replay(store);
    final fresh = await repo.loadSnapshot();
    final synced = DateTime.now();
    await store?.cache.save(fresh, synced);
    final snapshot = _decorate(fresh, store, online: online, synced: synced);
    // Remember the away list for the session after build (a provider must
    // not be modified while another one is building).
    Future.microtask(() {
      if (!ref.mounted || fresh.away.isEmpty || fresh.lastAppOpen == null) {
        return;
      }
      ref
          .read(homeSessionProvider.notifier)
          .captureAway(fresh.lastAppOpen!, fresh.away);
    });
    return snapshot;
  }

  HomeSnapshot _decorate(
    HomeSnapshot fresh,
    HomeLocalStore? store, {
    required bool online,
    required DateTime synced,
  }) {
    final withAway = HomeSnapshotOverlay.withSession(
      fresh,
      ref.read(homeSessionProvider),
    );
    return _queued(
      withAway.copyWith(online: online, lastSynced: synced),
      store,
    );
  }

  HomeSnapshot _queued(HomeSnapshot s, HomeLocalStore? store) {
    final pending = store?.queue.pendingTaskIds ?? const <String>{};
    if (pending.isEmpty) return s;
    return HomeSnapshotOverlay.withoutTasks(s, pending, DateTime.now());
  }

  Future<void> _replay(HomeLocalStore store) async {
    final completer = ref.read(homeTaskCompleterProvider);
    final synced = await store.queue.replay(
      (q) => completer.complete(q.taskId, q.completedOn),
      onError: (e, stack) =>
          TaskErrorReporter.report(e, stack, where: 'home_queue_replay'),
    );
    if (synced > 0) _invalidateSiblings();
  }

  /// Through the container: it outlives this notifier, so the lists refresh
  /// even when the write finishes after Home was disposed.
  void _invalidateSiblings() {
    ref.container
      ..invalidate(maintenanceTasksProvider)
      ..invalidate(homeHealthScoreProvider);
  }

  /// Pull-to-refresh and the error view's retry.
  Future<void> refresh() async {
    _invalidateSiblings();
    ref.invalidateSelf();
    await future;
  }

  /// Reloads quietly after a write so the score and counts catch up. Never
  /// shows a spinner; a failure keeps the optimistic state.
  Future<void> _reconcile() async {
    try {
      final fresh = await ref.read(homeRepositoryProvider).loadSnapshot();
      if (!ref.mounted) return;
      final store = await ref.read(homeLocalStoreProvider.future);
      final synced = DateTime.now();
      await store?.cache.save(fresh, synced);
      if (!ref.mounted) return;
      state = AsyncData(_decorate(fresh, store, online: true, synced: synced));
    } catch (_) {
      // Optimistic state stays; the next refresh reconciles.
    }
  }

  /// Checks a task off. Online it logs the completion through Maintenance;
  /// offline it is queued on the phone. Returns what Undo needs.
  Future<HomeMarkDoneOutcome> markDone(String taskId) async {
    final before = state.value;
    if (before == null) throw StateError('Home is not loaded');
    final today = HomeFormat.dateOnly(DateTime.now());
    state = AsyncData(HomeSnapshotOverlay.withoutTask(before, taskId, today));
    if (!before.online) {
      final store = await ref.read(homeLocalStoreProvider.future);
      await store?.queue.enqueue(taskId, today);
      return HomeMarkDoneOutcome(
        taskId: taskId,
        completedOn: today,
        previous: before,
        queued: true,
      );
    }
    final completer = ref.read(homeTaskCompleterProvider);
    final CompletionReceipt receipt;
    try {
      receipt = await completer.complete(taskId, today);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
    _invalidateSiblings();
    _reconcile();
    return HomeMarkDoneOutcome(
      taskId: taskId,
      completedOn: today,
      previous: before,
      queued: false,
      receipt: receipt,
    );
  }

  /// Undo of [markDone].
  Future<void> undoMarkDone(HomeMarkDoneOutcome outcome) async {
    final current = state.value;
    state = AsyncData(outcome.previous);
    try {
      if (outcome.queued) {
        final store = await ref.read(homeLocalStoreProvider.future);
        await store?.queue.remove(outcome.taskId, outcome.completedOn);
        return;
      }
      await ref
          .read(homeTaskCompleterProvider)
          .undo(outcome.taskId, outcome.receipt!);
    } catch (_) {
      if (current != null && ref.mounted) state = AsyncData(current);
      rethrow;
    }
    _invalidateSiblings();
    _reconcile();
  }

  /// Writes `last_app_open` once per session, then syncs the time zone. The screen calls it from
  /// `initState` plus one post-frame read, never from `build()`. A failure is
  /// swallowed (a secondary write must never block Home) and retried on the
  /// next call.
  Future<void> markAppOpened() async {
    if (ref.read(homeSessionProvider).appOpenRecorded) return;
    try {
      await ref.read(homeRepositoryProvider).markAppOpened();
      if (ref.mounted) {
        ref.read(homeSessionProvider.notifier).markAppOpenRecorded();
      }
    } catch (_) {
      // Retried the next time Home opens.
    }
    await _syncTimeZone();
  }

  /// Saves the device time zone when it differs from the stored one. Silent
  /// on failure; never blocks Home.
  Future<void> _syncTimeZone() async {
    if (!ref.mounted) return;
    try {
      await ref.read(timeZoneSyncProvider).sync();
    } catch (_) {
      // Retried the next time Home opens.
    }
  }

  Future<void> hideSetupGuide() async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(before.copyWith(setupHidden: true));
    try {
      await ref.read(homeRepositoryProvider).hideSetupGuide();
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> markRemindersReviewed() async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(HomeSnapshotOverlay.remindersReviewed(before));
    try {
      await ref.read(homeRepositoryProvider).markRemindersReviewed();
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}
