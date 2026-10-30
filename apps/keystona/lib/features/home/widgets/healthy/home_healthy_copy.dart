/// Copy of the healthy and offline Home states that is not in `HomeCopy`.
/// Everything here is invented (the kit does not draw it).
abstract final class HomeHealthyCopy {
  /// Toast when Mark done fails and the task comes back.
  static const String markDoneFailed = 'Couldn’t mark that done';
  static const String markDoneFailedSub =
      'Check your connection and try again.';

  /// Toast when Undo fails.
  static const String undoFailed = 'Couldn’t undo that';

  /// Subtitle of the Undo toast when the check-off was saved on the phone.
  static const String markedDoneQueuedSub = 'Syncs when you’re back online';

  /// Screen-reader label of the card's "Done · will sync" button (tapping it
  /// takes the check-off back, like the kit's toggle).
  static const String undoQueuedLabel = 'Done, will sync. Tap to undo.';

  /// "1 more · Insurance renews in 9 days" (kit 2.2; invented only in that it
  /// is composed from the snapshot's label).
  static String more(String label) => '1 more · \$label';
}
