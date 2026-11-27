/// Copy of the swipe and the snooze picker (board MmSwipeTask).
abstract final class TaskSwipeCopy {
  static const String done = 'Done';
  static const String snooze = 'Snooze';
  static const String snoozeUntil = 'Snooze until…';
  static const String tomorrow = 'Tomorrow';
  static const String thisWeekend = 'This weekend';
  static const String nextWeek = 'Next week';
  static const String pickDate = 'Pick a date';
  static const String pickDateDetail = '…';
  static String snoozedTo(String date) => 'Snoozed to $date';
}
