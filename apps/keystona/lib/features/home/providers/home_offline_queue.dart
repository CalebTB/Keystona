import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../../core/theme/aurora_motion.dart';
import '../services/home_format.dart';

/// A "Mark done" tapped while offline, waiting to sync.
class QueuedCompletion {
  const QueuedCompletion({
    required this.taskId,
    required this.completedOn,
    required this.queuedAt,
  });

  factory QueuedCompletion.fromJson(Map<String, dynamic> json) =>
      QueuedCompletion(
        taskId: json['task_id'] as String,
        completedOn: DateTime.parse(json['completed_on'] as String),
        queuedAt: DateTime.parse(json['queued_at'] as String),
      );

  final String taskId;

  /// Calendar day the user checked it off (local midnight).
  final DateTime completedOn;
  final DateTime queuedAt;

  Map<String, dynamic> toJson() => {
    'task_id': taskId,
    'completed_on': completedOn.toIso8601String(),
    'queued_at': queuedAt.toIso8601String(),
  };

  bool sameAs(String id, DateTime day) =>
      taskId == id && HomeFormat.daysBetween(completedOn, day) == 0;
}

/// Thrown (or any `PostgrestException`) when the server answered no to a
/// queued change: it is dropped from the queue, not retried.
class QueueRejection implements Exception {
  const QueueRejection([this.reason]);

  final String? reason;

  @override
  String toString() => 'QueueRejection($reason)';
}

enum QueueEventKind {
  /// Added to the queue.
  enqueued,

  /// Taken out without a send (Undo) or after an ack.
  removed,

  /// A drain starts; [QueueEvent.count] is how many entries it will send.
  drainStart,

  /// The server acknowledged this entry (lime).
  acked,

  /// The server rejected this entry; it is dropped.
  rejected,

  /// A drain is over; [QueueEvent.count] is how many were acknowledged.
  drainEnd,
}

/// A change to a user's queue, for the rows and the banner (D9).
class QueueEvent {
  const QueueEvent(this.kind, this.userId, {this.taskId, this.count = 0});

  final QueueEventKind kind;
  final String userId;
  final String? taskId;
  final int count;
}

/// Offline "Mark done" queue (D5, D9): a small JSON list in SharedPreferences,
/// one list per signed-in user, idempotent on task id plus completion day.
/// Nothing else is queued; other writes are blocked while offline.
class HomeOfflineQueue {
  HomeOfflineQueue(this._prefs, this.userId);

  final SharedPreferences _prefs;
  final String userId;

  static final StreamController<QueueEvent> _events =
      StreamController<QueueEvent>.broadcast();

  /// Every change to any queue; filter on [QueueEvent.userId].
  static Stream<QueueEvent> get events => _events.stream;

  static final Set<String> _draining = <String>{};

  void _emit(QueueEventKind kind, {String? taskId, int count = 0}) {
    if (_events.hasListener) {
      _events.add(QueueEvent(kind, userId, taskId: taskId, count: count));
    }
  }

  static String keyFor(String userId) => 'home_offline_queue_$userId';

  String get _key => keyFor(userId);

  /// Everything waiting, oldest first.
  List<QueuedCompletion> all() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final j in (jsonDecode(raw) as List<dynamic>))
          QueuedCompletion.fromJson((j as Map).cast<String, dynamic>()),
      ];
    } catch (_) {
      return const [];
    }
  }

  Set<String> get pendingTaskIds => {for (final q in all()) q.taskId};

  bool contains(String taskId) => all().any((q) => q.taskId == taskId);

  /// Adds the completion. False (and no change) when the same task and day
  /// is already queued.
  Future<bool> enqueue(
    String taskId,
    DateTime completedOn, {
    DateTime? now,
  }) async {
    final day = HomeFormat.dateOnly(completedOn);
    final list = all();
    if (list.any((q) => q.sameAs(taskId, day))) return false;
    await _write([
      ...list,
      QueuedCompletion(
        taskId: taskId,
        completedOn: day,
        queuedAt: now ?? DateTime.now(),
      ),
    ]);
    _emit(QueueEventKind.enqueued, taskId: taskId);
    return true;
  }

  Future<void> remove(String taskId, DateTime completedOn) async {
    final day = HomeFormat.dateOnly(completedOn);
    await _write([
      for (final q in all())
        if (!q.sameAs(taskId, day)) q,
    ]);
    _emit(QueueEventKind.removed, taskId: taskId);
  }

  /// Sends every entry with [send], oldest first, [gap] apart while someone
  /// listens to [events] (the rows animate). An entry leaves the queue only
  /// after its send succeeded; a rejection ([QueueRejection] or a
  /// `PostgrestException`) drops it; any other failure keeps it (the rest
  /// still run); every failure is passed to [onError]. Returns how many synced. A second call while one is running
  /// for this user returns 0.
  Future<int> replay(
    Future<void> Function(QueuedCompletion) send, {
    Duration gap = AuroraMotionOffline.drainGap,
    void Function(Object error, StackTrace stack)? onError,
  }) async {
    if (!_draining.add(userId)) return 0;
    var synced = 0;
    try {
      final entries = all();
      if (entries.isEmpty) return 0;
      _emit(QueueEventKind.drainStart, count: entries.length);
      var first = true;
      for (final q in entries) {
        if (!first && _events.hasListener) await Future<void>.delayed(gap);
        first = false;
        try {
          await send(q);
          synced++;
          _emit(QueueEventKind.acked, taskId: q.taskId);
          await remove(q.taskId, q.completedOn);
        } catch (e, stack) {
          onError?.call(e, stack);
          if (e is QueueRejection || e is PostgrestException) {
            await remove(q.taskId, q.completedOn);
            _emit(QueueEventKind.rejected, taskId: q.taskId);
          }
          // Anything else stays queued; the next reconnect retries it.
        }
      }
    } finally {
      _draining.remove(userId);
      _emit(QueueEventKind.drainEnd, count: synced);
    }
    return synced;
  }

  /// Sign-out: drops this user's queue.
  Future<void> clear() => _prefs.remove(_key);

  Future<void> _write(List<QueuedCompletion> list) => list.isEmpty
      ? _prefs.remove(_key)
      : _prefs.setString(_key, jsonEncode([for (final q in list) q.toJson()]));
}
