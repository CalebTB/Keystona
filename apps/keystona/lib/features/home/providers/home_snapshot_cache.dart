import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/home_snapshot.dart';

/// The last Home snapshot as JSON (D5), one per signed-in user, so Home can
/// show something offline with its "last synced" time.
class HomeSnapshotCache {
  HomeSnapshotCache(this._prefs, this.userId);

  final SharedPreferences _prefs;
  final String userId;

  static String keyFor(String userId) => 'home_snapshot_cache_$userId';

  String get _key => keyFor(userId);

  Future<void> save(HomeSnapshot snapshot, DateTime syncedAt) =>
      _prefs.setString(
        _key,
        jsonEncode(
          snapshot.copyWith(lastSynced: syncedAt, online: true).toJson(),
        ),
      );

  /// The cached snapshot with [HomeSnapshot.lastSynced], or null.
  HomeSnapshot? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return HomeSnapshot.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Sign-out: drops this user's cache.
  Future<void> clear() => _prefs.remove(_key);
}
