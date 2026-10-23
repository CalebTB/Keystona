/// "4 MIN AGO" style label for the Hub eyebrow.
abstract final class HubSyncLabel {
  static const _minutesPerHour = 60;
  static const _hoursPerDay = 24;

  /// Null when never synced. Under a minute reads "JUST NOW".
  static String? of(DateTime? synced, {required DateTime now}) {
    if (synced == null) return null;
    final diff = now.difference(synced);
    if (diff.inMinutes < 1) return 'JUST NOW';
    if (diff.inMinutes < _minutesPerHour) return '${diff.inMinutes} MIN AGO';
    if (diff.inHours < _hoursPerDay) return '${diff.inHours} HR AGO';
    return '${diff.inDays} DAY${diff.inDays == 1 ? '' : 'S'} AGO';
  }
}
