import 'dart:async';

import '../../../core/theme/aurora_emergency_cache.dart';
import 'emergency_bundle.dart';
import 'emergency_cache_store.dart';
import 'emergency_connectivity.dart';
import 'emergency_photo_files.dart';
import 'emergency_sync_source.dart';

/// Pulls the full Emergency bundle into the cache. Triggers: app open
/// ([start]), after each write and pull-to-refresh ([requestSync]), and when
/// the connection comes back. Never throws; a failed sync leaves the cache as
/// it was.
class EmergencySyncService {
  EmergencySyncService({
    required EmergencySyncSource source,
    required EmergencyCacheStore store,
    required EmergencyPhotoFiles files,
    required EmergencyConnectivity connectivity,
    DateTime Function()? clock,
  })  : _source = source,
        _store = store,
        _files = files,
        _connectivity = connectivity,
        _clock = clock ?? DateTime.now;

  /// Syncs triggered by plain reads run at most this often; writes and
  /// pull-to-refresh pass `force`.
  static const Duration minGap = EmergencyCacheTimings.minSyncGap;

  final EmergencySyncSource _source;
  final EmergencyCacheStore _store;
  final EmergencyPhotoFiles _files;
  final EmergencyConnectivity _connectivity;
  final DateTime Function() _clock;

  StreamSubscription<bool>? _subscription;
  Future<bool>? _running;
  DateTime? _lastAttempt;
  bool _wasOnline = true;

  /// App open: one sync now, and another each time the connection returns.
  void start() {
    unawaited(sync());
    _subscription ??= _connectivity.changes.listen((online) {
      if (online && !_wasOnline) unawaited(sync(force: true));
      _wasOnline = online;
    });
  }

  Future<void> dispose() async => _subscription?.cancel();

  /// Fire-and-forget: sync soon (throttled unless [force]).
  void requestSync({bool force = false}) => unawaited(sync(force: force));

  /// Runs a full refresh. Returns true when the cache was replaced. Calls
  /// while one is running share its result.
  Future<bool> sync({bool force = false}) {
    final running = _running;
    if (running != null) return running;
    final last = _lastAttempt;
    if (!force && last != null && _clock().difference(last) < minGap) {
      return Future.value(false);
    }
    return _running = _run().whenComplete(() => _running = null);
  }

  Future<bool> _run() async {
    _lastAttempt = _clock();
    try {
      if (!await _connectivity.isOnline()) return false;
      final bundle = await _source.fetch();
      await _store.applyBundle(bundle);
      await _downloadPhotos(bundle);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _downloadPhotos(EmergencyBundle bundle) async {
    final keep = <String>{for (final p in bundle.photos) p.filePath};
    for (final path in keep) {
      if (await _files.localPath(path) != null) continue;
      final url = bundle.photoUrlsByPath[path];
      if (url != null) await _files.download(path, url);
    }
    await _files.retainOnly(keep);
  }
}
