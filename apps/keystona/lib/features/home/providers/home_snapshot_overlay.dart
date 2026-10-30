import '../models/home_snapshot.dart';
import '../models/home_task.dart';
import '../services/home_format.dart';
import '../services/setup_steps_service.dart';
import 'home_session_provider.dart';

/// Pure edits applied to a [HomeSnapshot] by the Home notifier (optimistic
/// writes, the offline queue, the session's away list).
abstract final class HomeSnapshotOverlay {
  /// [s] without task [taskId]: gone from overdue and Coming up, added to
  /// Done (newest first, capped at [doneRows]).
  static HomeSnapshot withoutTask(
    HomeSnapshot s,
    String taskId,
    DateTime today, {
    int doneRows = 4,
  }) {
    final all = [...s.overdue, ...s.upcoming];
    final matches = all.where((t) => t.id == taskId);
    if (matches.isEmpty) return s;
    final task = matches.first;
    final wasUpcoming = s.upcoming.any((t) => t.id == taskId);
    return s.copyWith(
      overdue: [
        for (final t in s.overdue)
          if (t.id != taskId) t,
      ],
      upcoming: [
        for (final t in s.upcoming)
          if (t.id != taskId) t,
      ],
      upcomingCount: wasUpcoming ? s.upcomingCount - 1 : s.upcomingCount,
      done: [
        HomeDoneTask(
          taskId: taskId,
          name: task.name,
          completedDate: HomeFormat.dateOnly(today),
        ),
        ...s.done,
      ].take(doneRows).toList(),
      doneCount: s.doneCount + 1,
    );
  }

  /// [s] without every task in [pending] (queued offline completions).
  static HomeSnapshot withoutTasks(
    HomeSnapshot s,
    Set<String> pending,
    DateTime today,
  ) {
    var out = s;
    for (final id in pending) {
      out = withoutTask(out, id, today);
    }
    return out;
  }

  /// Keeps "While you were away" for the whole session. The server forgets
  /// it once `last_app_open` is written, so the first list is remembered;
  /// once the user has seen it, it is gone and the home counts as visited.
  static HomeSnapshot withSession(HomeSnapshot s, HomeSession session) {
    if (session.awaySeen) {
      return s.copyWith(away: const [], lastAppOpen: s.now);
    }
    final base = session.awayBaseline;
    if (base == null) return s;
    return s.copyWith(lastAppOpen: base.lastOpen, away: base.items);
  }

  /// "Review your reminders" marked done.
  static HomeSnapshot remindersReviewed(HomeSnapshot s) => s.copyWith(
    setupSteps: [
      for (final step in s.setupSteps)
        if (step.id == SetupStepId.reminders)
          step.copyWith(done: true, progress: 1)
        else
          step,
    ],
  );

  /// Whether the setup guide shows (not hidden, steps left).
  static bool setupShowing(HomeSnapshot s) =>
      !s.setupHidden && !SetupStepsService.isComplete(s.setupSteps);
}
