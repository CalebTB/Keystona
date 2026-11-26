/// Words the app shell shows (copied exactly from the motion boards).
abstract final class ShellCopy {
  /// D5 (MxUpload): the offline banner on Docs.
  static const String offlineUploads =
      'Offline · uploads will finish when you’re back';

  /// Semantics label of the Docs tab badge.
  static String newDocuments(int n) =>
      n == 1 ? '1 new document' : '$n new documents';
}
