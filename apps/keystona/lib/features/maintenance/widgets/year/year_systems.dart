import '../../models/maintenance_task.dart';
import '../../models/tasks_year_data.dart';

/// A system with the open tasks that belong to it this year.
class YearSystem {
  const YearSystem(this.name, this.count);

  final String name;
  final int count;
}

/// Systems for the picker, read from the tasks the year screen already loaded
/// (`MaintenanceTask.linkedSystemName`). Tasks with no linked system only
/// show under "All systems".
abstract final class YearSystems {
  /// Every linked system, most tasks first then A to Z. Counts match what the
  /// chart shows once the system is picked (overdue plus the next 12 months).
  static List<YearSystem> of(
    List<MaintenanceTask> all, {
    required DateTime today,
  }) {
    final byName = <String, List<MaintenanceTask>>{};
    for (final task in all) {
      final name = task.linkedSystemName?.trim();
      if (name == null || name.isEmpty) continue;
      (byName[name] ??= []).add(task);
    }
    final systems = [
      for (final e in byName.entries)
        YearSystem(e.key, TasksYearData.from(e.value, today: today).openCount),
    ]..removeWhere((s) => s.count == 0);
    systems.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : a.name.compareTo(b.name);
    });
    return systems;
  }

  /// Tasks of [system] (all tasks when null).
  static List<MaintenanceTask> scope(
    List<MaintenanceTask> all,
    String? system,
  ) => system == null
      ? all
      : all.where((t) => t.linkedSystemName?.trim() == system).toList();

  /// The month to show after picking a system: the current one when it has a
  /// task, else the next with one, else the first with one, else [current].
  static int monthToShow(TasksYearData data, int current) {
    final months = data.months;
    for (var i = current; i < months.length; i++) {
      if (months[i].count > 0) return i;
    }
    for (var i = 0; i < current; i++) {
      if (months[i].count > 0) return i;
    }
    return current;
  }
}
