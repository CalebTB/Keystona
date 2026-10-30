import '../models/home_snapshot.dart';
import '../models/home_task.dart';
import 'home_format.dart';

/// A warranty that ended while the user was away.
class AwayWarranty {
  const AwayWarranty({
    required this.id,
    required this.name,
    required this.endedOn,
    this.brand,
  });

  final String id;
  final String name;
  final String? brand;
  final DateTime endedOn;
}

/// A project that finished while the user was away.
class AwayProject {
  const AwayProject({
    required this.id,
    required this.name,
    required this.endedOn,
    this.spent,
    this.budget,
  });

  final String id;
  final String name;
  final DateTime endedOn;
  final double? spent;
  final double? budget;
}

/// Builds "While you were away" rows (kit 2.28). Pure.
abstract final class AwayService {
  /// Most rows shown.
  static const int maxRows = 5;

  /// Rows from the tasks that came due after [lastOpen], warranties that
  /// ended and projects finished in that time. Tasks first (oldest due
  /// first), then warranties, then projects.
  static List<AwayItem> build({
    required DateTime lastOpen,
    required DateTime now,
    required List<HomeTask> overdue,
    List<AwayWarranty> warranties = const [],
    List<AwayProject> projects = const [],
  }) {
    final since = HomeFormat.dateOnly(lastOpen);
    final tasks = [
      for (final t in overdue)
        if (t.dueDate.isAfter(since)) t,
    ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final items = <AwayItem>[
      for (final t in tasks)
        AwayItem(
          id: t.id,
          kind: AwayKind.task,
          tone: AwayTone.urgent,
          title: t.name,
          detail: _join([
            'CAME DUE ${HomeFormat.shortDate(t.dueDate)}',
            HomeFormat.minutes(t.estimatedMinutes),
          ]),
          trailing: HomeFormat.overdueShort(t, now),
          occurredOn: t.dueDate,
        ),
      for (final w in warranties)
        if (w.endedOn.isAfter(since))
          AwayItem(
            id: w.id,
            kind: AwayKind.warranty,
            tone: AwayTone.ended,
            title: '${w.name} warranty ended',
            detail: _join([
              HomeFormat.shortDate(w.endedOn),
              w.brand?.toUpperCase(),
              'NOTHING TO DO',
            ]),
            trailing: 'ENDED',
            occurredOn: w.endedOn,
          ),
      for (final p in projects)
        if (p.endedOn.isAfter(since))
          AwayItem(
            id: p.id,
            kind: AwayKind.project,
            tone: AwayTone.done,
            title: '${p.name} finished',
            detail: _projectDetail(p),
            trailing: 'DONE',
            occurredOn: p.endedOn,
          ),
    ];
    return items.take(maxRows).toList();
  }

  static String _projectDetail(AwayProject p) {
    final spent = p.spent;
    final budget = p.budget;
    final money = spent == null || budget == null || budget <= 0
        ? null
        : '${HomeFormat.money(spent)} OF ${HomeFormat.money(budget)}';
    final verdict = spent == null || budget == null || budget <= 0
        ? null
        : spent <= budget
        ? 'ON BUDGET'
        : 'OVER BUDGET';
    return _join([HomeFormat.shortDate(p.endedOn), money, verdict]);
  }

  /// "OCT 4 → DEC 12".
  static String rangeLabel(DateTime lastOpen, DateTime now) =>
      '${HomeFormat.shortDate(lastOpen)} → ${HomeFormat.shortDate(now)}';

  /// Tasks among [items] (the "Catch up on 3 tasks" count).
  static int taskCount(List<AwayItem> items) =>
      items.where((i) => i.kind == AwayKind.task).length;

  /// "Catch up on 3 tasks".
  static String catchUpLabel(List<AwayItem> items) =>
      'Catch up on ${HomeFormat.tasks(taskCount(items))}';

  static String _join(List<String?> parts) =>
      parts.whereType<String>().join(' · ');
}
