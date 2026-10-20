/// How the "Log a repair or service" sheet closed after a confirmed change.
enum LogServiceOutcome {
  /// The entry was added or updated.
  saved,

  /// The entry was removed (edit mode only).
  removed,
}
