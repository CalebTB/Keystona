/// Thrown by the cached repository when a write is attempted without a
/// connection. Emergency data is read-only offline; the UI catches this and
/// says a connection is needed.
class OfflineWriteException implements Exception {
  const OfflineWriteException();

  @override
  String toString() => 'OfflineWriteException: a connection is needed';
}

/// Thrown when the phone is offline and the cache has never been filled, so
/// there is nothing to show. The screens show their error state with retry.
class EmergencyCacheEmptyException implements Exception {
  const EmergencyCacheEmptyException();

  @override
  String toString() => 'EmergencyCacheEmptyException: nothing saved yet';
}
