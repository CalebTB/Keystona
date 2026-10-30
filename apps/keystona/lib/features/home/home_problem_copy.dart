/// Copy of the problem states (kit: HomeNeedsAttention, HomeAtRisk,
/// HomeReturning). Lines marked "invented" are not drawn in the kit.
abstract final class HomeProblemCopy {
  static String overdueLabel(int n) => '$n OVERDUE';
  static String reviewAll(int n) => 'Review all $n overdue';
  static String moreOverdue(int n) => '+ $n MORE OVERDUE';
  static const String quickWinsLead = 'Quick wins:';
  static const String newKey = 'NEW';

  /// "WHILE YOU WERE AWAY · OCT 4 → DEC 12".
  static String awayHeader(String range) => 'WHILE YOU WERE AWAY · $range';

  /// Invented: label of the Mark done button while it checks off.
  static const String done = 'Done';

  /// Invented: toasts when a write fails.
  static const String markDoneFailed = 'Couldn’t mark that done. Try again.';
  static const String undoFailed = 'Couldn’t undo. Try again.';
}
