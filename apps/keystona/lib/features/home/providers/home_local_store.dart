import 'package:shared_preferences/shared_preferences.dart';

import 'home_offline_queue.dart';
import 'home_snapshot_cache.dart';

/// The two per-user offline stores of the Home tab.
class HomeLocalStore {
  HomeLocalStore(SharedPreferences prefs, String userId)
    : queue = HomeOfflineQueue(prefs, userId),
      cache = HomeSnapshotCache(prefs, userId);

  final HomeOfflineQueue queue;
  final HomeSnapshotCache cache;

  /// Sign-out: nothing of this user stays on the phone.
  Future<void> clear() async {
    await queue.clear();
    await cache.clear();
  }

  /// Sign-out when only the previous user's id is left.
  static Future<void> clearFor(SharedPreferences prefs, String userId) =>
      HomeLocalStore(prefs, userId).clear();
}
