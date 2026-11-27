/// Words the app shell shows (copied exactly from the motion boards).
abstract final class ShellCopy {
  /// Semantics label of the Docs tab badge.
  static String newDocuments(int n) =>
      n == 1 ? '1 new document' : '$n new documents';
}
