import '../models/home_snapshot.dart';
import '../models/home_task.dart';

/// The "Quick wins" card of the at-risk state.
class QuickWins {
  const QuickWins({
    required this.tasks,
    required this.totalMinutes,
    required this.recoversAbove,
  });

  /// The shortest overdue tasks, shortest first.
  final List<HomeTask> tasks;
  final int totalMinutes;

  /// Score the sentence promises ("back above 50"); null when not claimed.
  final int? recoversAbove;

  /// "the 3 shortest take 35 minutes together and get you back above 50."
  /// (the card prints "Quick wins:" in bold before it).
  String get sentence {
    final base =
        'the ${tasks.length} shortest take $totalMinutes minutes '
        'together';
    return recoversAbove == null
        ? '$base.'
        : '$base and get you back above $recoversAbove.';
  }
}

abstract final class QuickWinsService {
  /// Tasks in the card.
  static const int winCount = 3;

  /// Overdue tasks needed before the card shows (kit: 8 overdue; the matrix
  /// says "4 or more").
  static const int minOverdue = 4;

  /// Score the card promises to get back above.
  static const int recoveryTarget = 50;

  /// Null when the card should not show.
  static QuickWins? build(List<HomeTask> overdue, HomeScore score) {
    if (overdue.length < minOverdue) return null;
    final timed = [
      for (final t in overdue)
        if ((t.estimatedMinutes ?? 0) > 0) t,
    ]..sort((a, b) => a.estimatedMinutes!.compareTo(b.estimatedMinutes!));
    if (timed.length < winCount) return null;
    final wins = timed.take(winCount).toList();
    return QuickWins(
      tasks: wins,
      totalMinutes: wins.fold(0, (sum, t) => sum + t.estimatedMinutes!),
      recoversAbove: score.composite < recoveryTarget ? recoveryTarget : null,
    );
  }
}
