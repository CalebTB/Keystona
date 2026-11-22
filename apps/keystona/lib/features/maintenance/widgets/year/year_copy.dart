/// Copy for the system picker on All tasks (board MxPickSystem).
abstract final class YearCopy {
  static String taskCount(int n) => n == 1 ? '1 task' : '$n tasks';

  /// "FURNACE · 1 TASK THIS YEAR", the eyebrow while a system is picked.
  static String systemEyebrow(String system, int n) =>
      '${system.toUpperCase()} · ${n == 1 ? '1 TASK' : '$n TASKS'} THIS YEAR';

  static const String allSystems = 'All systems';
  static String removeSystem(String system) => 'Remove $system filter';
  static String pickSystem(String system, int n) => '$system, ${taskCount(n)}';
}
