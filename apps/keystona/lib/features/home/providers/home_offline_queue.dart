import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

/// Offline "Mark done" queue (D5): a small JSON list in SharedPreferences,
/// one list per signed-in user, idempotent on task id plus completion day.
/// Nothing else is queued; other writes are blocked while offline.
class HomeOfflineQueue {
  HomeOfflineQueue(this._prefs, this.userId);

  final SharedPreferences _prefs;
  final String userId;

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
    return true;
  }

  Future<void> remove(String taskId, DateTime completedOn) async {
    final day = HomeFormat.dateOnly(completedOn);
    await _write([
      for (final q in all())
        if (!q.sameAs(taskId, day)) q,
    ]);
  }

  /// Sends every entry with [send], oldest first. An entry leaves the queue
  /// only after its send succeeded; a failure keeps it (and the rest still
  /// run). Returns how many synced.
  Future<int> replay(Future<void> Function(QueuedCompletion) send) async {
    var synced = 0;
    for (final q in all()) {
      try {
        await send(q);
        await remove(q.taskId, q.completedOn);
        synced++;
      } catch (_) {
        // Stays queued; the next reconnect retries it.
      }
    }
    return synced;
  }

  /// Sign-out: drops this user's queue.
  Future<void> clear() => _prefs.remove(_key);

  Future<void> _write(List<QueuedCompletion> list) => list.isEmpty
      ? _prefs.remove(_key)
      : _prefs.setString(_key, jsonEncode([for (final q in list) q.toJson()]));
}
